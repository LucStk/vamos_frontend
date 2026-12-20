import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/stored_composition.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layers_repository.dart';

/// Un plan tel que l'application le tient : ce qu'il est maintenant, et ce
/// que le serveur en a confirmé. Comme un `GraphNode`, mais un plan peut
/// aussi ne plus être là ([current] null) le temps que le serveur le retire.
final class LayerNode {
  const LayerNode({this.current, this.confirmed, this.revision = 0});

  /// Ce que la carte montre ; null : retiré, pas encore confirmé.
  final StoredSketch? current;

  /// Ce que le serveur en garde ; null : il ne l'a pas.
  final StoredSketch? confirmed;

  /// [LayersStore.writes] au moment de la dernière écriture d'ici. Seule la
  /// dernière écriture d'un plan peut le faire revenir à [confirmed] : une
  /// plus ancienne refusée est de toute façon dépassée par elle.
  final int revision;
}

/// Les calques d'un propriétaire : les plans, leur rangement et leurs
/// compositions, dans un seul état. Comme `RouteStore` pour la route : une
/// valeur, que [LayersStoreEditor] fait avancer et que l'application monte
/// sur un provider.
///
/// Optimiste : une écriture change l'état tout de suite, et le serveur suit.
/// Le crayon, la gomme et Annuler n'attendent ainsi jamais le réseau.
final class LayersStore {
  LayersStore._({
    required this.isRead,
    required this.nodes,
    required this.plans,
    required this.arrangement,
    required this.compositions,
    required this.writes,
  });

  /// Rien de lu.
  static final empty = LayersStore._(
    isRead: false,
    nodes: const {},
    plans: const [],
    arrangement: const (order: [], hidden: {}, folders: []),
    compositions: const [],
    writes: 0,
  );

  /// Les calques ont été lus au serveur au moins une fois.
  final bool isRead;

  final Map<Id<StoredSketch>, LayerNode> nodes;

  /// Les plans là maintenant, du plus récemment modifié au plus ancien.
  /// Gardés d'une copie à l'autre tant qu'ils ne changent pas : qui ne lit
  /// qu'eux n'est pas réveillé par un rangement.
  final List<StoredSketch> plans;

  /// Leur ordre, du dessus au dessous, ceux qui sont masqués, et les
  /// dossiers.
  final LayerArrangement arrangement;

  final List<StoredComposition> compositions;

  /// Combien d'écritures de plans sont parties d'ici.
  final int writes;

  /// Les calques tels que le serveur vient de les rendre. Les plans écrits
  /// ici depuis [since] ([writes] quand la lecture est partie) gardent ce
  /// qu'on y a mis : leur écriture part après la lecture.
  LayersStore readFrom(LayersRead read, {required int since}) {
    final next = {
      for (final p in read.plans) p.id: LayerNode(current: p, confirmed: p),
    };
    for (final MapEntry(key: id, value: local) in nodes.entries) {
      if (local.revision <= since) continue;
      final server = next[id]?.confirmed;
      if (local.current == null && server == null) {
        next.remove(id);
      } else {
        next[id] = LayerNode(
          current: local.current,
          confirmed: server,
          revision: local.revision,
        );
      }
    }
    return LayersStore._(
      isRead: true,
      nodes: next,
      plans: _plansOf(next),
      arrangement: read.arrangement,
      compositions: read.compositions,
      writes: writes,
    );
  }

  // --- Les plans -----------------------------------------------------------

  /// Ajoute [plan], ou remplace celui qui a le même id.
  LayersStore saved(StoredSketch plan) => _written(plan.id, plan);

  /// Retire le plan [planId].
  LayersStore removed(Id<StoredSketch> planId) => _written(planId, null);

  /// Le serveur garde [value] pour le plan [planId] ; null : il ne l'a plus.
  LayersStore confirmed(Id<StoredSketch> planId, StoredSketch? value) {
    final node = nodes[planId];
    if (node == null && value == null) return this;
    return _withNode(
      planId,
      LayerNode(
        current: node == null ? value : node.current,
        confirmed: value,
        revision: node?.revision ?? 0,
      ),
    );
  }

  /// Le serveur a refusé l'écriture [revision] du plan [planId] : s'il n'a
  /// pas été réécrit depuis, il revient à ce que le serveur en garde.
  LayersStore reverted(Id<StoredSketch> planId, int revision) {
    final node = nodes[planId];
    if (node == null || node.revision != revision) return this;
    return _withNode(
      planId,
      LayerNode(
        current: node.confirmed,
        confirmed: node.confirmed,
        revision: node.revision,
      ),
    );
  }

  /// Un plan que le serveur vient de calculer, donc déjà gardé.
  LayersStore computed(StoredSketch plan) => _withNode(
    plan.id,
    LayerNode(
      current: plan,
      confirmed: plan,
      revision: nodes[plan.id]?.revision ?? 0,
    ),
  );

  // --- Le rangement et les compositions ------------------------------------

  LayersStore arranged(LayerArrangement next) => _copy(arrangement: next);

  /// Ajoute [composition], ou remplace celle de même id.
  LayersStore withComposition(StoredComposition composition) => _copy(
    compositions: [
      composition,
      for (final c in compositions)
        if (c.id != composition.id) c,
    ],
  );

  /// [compositionId] devient l'itinéraire suivi ; null : plus d'itinéraire.
  LayersStore following(Id<StoredComposition>? compositionId) => _copy(
    compositions: [
      for (final c in compositions)
        StoredComposition(
          id: c.id,
          title: c.title,
          pieces: c.pieces,
          updatedAt: c.updatedAt,
          followed: c.id == compositionId,
        ),
    ],
  );

  /// Oublie la composition, pas ses calques.
  LayersStore withoutComposition(Id<StoredComposition> compositionId) => _copy(
    compositions: [
      for (final c in compositions)
        if (c.id != compositionId) c,
    ],
  );

  // --- Copies --------------------------------------------------------------

  LayersStore _written(Id<StoredSketch> planId, StoredSketch? value) {
    final node = nodes[planId];
    final next = {
      ...nodes,
      planId: LayerNode(
        current: value,
        confirmed: node?.confirmed,
        revision: writes + 1,
      ),
    };
    return LayersStore._(
      isRead: isRead,
      nodes: next,
      plans: _plansOf(next),
      arrangement: arrangement,
      compositions: compositions,
      writes: writes + 1,
    );
  }

  /// [node] à la place de celui de [planId] ; un plan que personne n'a plus
  /// part.
  LayersStore _withNode(Id<StoredSketch> planId, LayerNode node) {
    final next = {...nodes, planId: node};
    if (node.current == null && node.confirmed == null) next.remove(planId);
    final changed = !identical(nodes[planId]?.current, node.current);
    return LayersStore._(
      isRead: isRead,
      nodes: next,
      plans: changed ? _plansOf(next) : plans,
      arrangement: arrangement,
      compositions: compositions,
      writes: writes,
    );
  }

  LayersStore _copy({
    LayerArrangement? arrangement,
    List<StoredComposition>? compositions,
  }) => LayersStore._(
    isRead: isRead,
    nodes: nodes,
    plans: plans,
    arrangement: arrangement ?? this.arrangement,
    compositions: compositions ?? this.compositions,
    writes: writes,
  );

  static List<StoredSketch> _plansOf(Map<Id<StoredSketch>, LayerNode> nodes) =>
      List.unmodifiable(
        [for (final n in nodes.values) ?n.current]
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
      );
}
