import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/layers/layer_arrangement.dart';
import 'package:path_editor/src/layers/store/layers_repository.dart';
import 'package:path_editor/src/model/stored_composition.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Un tracé tel que l'application le tient : ce qu'il est maintenant, et ce
/// que le serveur en a confirmé. Comme un `GraphNode`, mais un tracé peut
/// aussi ne plus être là ([current] null) le temps que le serveur le retire.
final class LayerNode {
  const LayerNode({this.current, this.confirmed, this.revision = 0});

  /// Ce que la carte montre ; null : retiré, pas encore confirmé.
  final StoredSketch? current;

  /// Ce que le serveur en garde ; null : il ne l'a pas.
  final StoredSketch? confirmed;

  /// [LayersStore.writes] au moment de la dernière écriture d'ici. Seule la
  /// dernière écriture d'un tracé peut le faire revenir à [confirmed] : une
  /// plus ancienne refusée est de toute façon dépassée par elle.
  final int revision;
}

/// Les calques d'un propriétaire : les tracés, leur rangement et leurs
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
    required this.sketches,
    required this.arrangement,
    required this.compositions,
    required this.writes,
  });

  /// Rien de lu.
  static final empty = LayersStore._(
    isRead: false,
    nodes: const {},
    sketches: const [],
    arrangement: const (order: [], hidden: {}, folders: []),
    compositions: const [],
    writes: 0,
  );

  /// Les calques ont été lus au serveur au moins une fois.
  final bool isRead;

  final Map<Id<StoredSketch>, LayerNode> nodes;

  /// Les tracés là maintenant, du plus récemment modifié au plus ancien.
  /// Gardés d'une copie à l'autre tant qu'ils ne changent pas : qui ne lit
  /// qu'eux n'est pas réveillé par un rangement.
  final List<StoredSketch> sketches;

  /// Leur ordre, du dessus au dessous, ceux qui sont masqués, et les
  /// dossiers.
  final LayerArrangement arrangement;

  final List<StoredComposition> compositions;

  /// Combien d'écritures de tracés sont parties d'ici.
  final int writes;

  /// Les calques tels que le serveur vient de les rendre. Les tracés écrits
  /// ici depuis [since] ([writes] quand la lecture est partie) gardent ce
  /// qu'on y a mis : leur écriture part après la lecture.
  LayersStore readFrom(LayersRead read, {required int since}) {
    final next = {
      for (final p in read.sketches) p.id: LayerNode(current: p, confirmed: p),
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
      sketches: _sketchesOf(next),
      arrangement: read.arrangement,
      compositions: read.compositions,
      writes: writes,
    );
  }

  // --- Les tracés -----------------------------------------------------------

  /// Ajoute [sketch], ou remplace celui qui a le même id.
  LayersStore saved(StoredSketch sketch) => _written(sketch.id, sketch);

  /// Retire le tracé [sketchId].
  LayersStore removed(Id<StoredSketch> sketchId) => _written(sketchId, null);

  /// Le serveur garde [value] pour le tracé [sketchId] ; null : il ne l'a plus.
  LayersStore confirmed(Id<StoredSketch> sketchId, StoredSketch? value) {
    final node = nodes[sketchId];
    if (node == null && value == null) return this;
    return _withNode(
      sketchId,
      LayerNode(
        current: node == null ? value : node.current,
        confirmed: value,
        revision: node?.revision ?? 0,
      ),
    );
  }

  /// Le serveur a refusé l'écriture [revision] du tracé [sketchId] : s'il n'a
  /// pas été réécrit depuis, il revient à ce que le serveur en garde.
  LayersStore reverted(Id<StoredSketch> sketchId, int revision) {
    final node = nodes[sketchId];
    if (node == null || node.revision != revision) return this;
    return _withNode(
      sketchId,
      LayerNode(
        current: node.confirmed,
        confirmed: node.confirmed,
        revision: node.revision,
      ),
    );
  }

  /// Un tracé que le serveur vient de calculer, donc déjà gardé.
  LayersStore computed(StoredSketch sketch) => _withNode(
    sketch.id,
    LayerNode(
      current: sketch,
      confirmed: sketch,
      revision: nodes[sketch.id]?.revision ?? 0,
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

  LayersStore _written(Id<StoredSketch> sketchId, StoredSketch? value) {
    final node = nodes[sketchId];
    final next = {
      ...nodes,
      sketchId: LayerNode(
        current: value,
        confirmed: node?.confirmed,
        revision: writes + 1,
      ),
    };
    return LayersStore._(
      isRead: isRead,
      nodes: next,
      sketches: _sketchesOf(next),
      arrangement: arrangement,
      compositions: compositions,
      writes: writes + 1,
    );
  }

  /// [node] à la place de celui de [sketchId] ; un tracé que personne n'a plus
  /// part.
  LayersStore _withNode(Id<StoredSketch> sketchId, LayerNode node) {
    final next = {...nodes, sketchId: node};
    if (node.current == null && node.confirmed == null) next.remove(sketchId);
    final changed = !identical(nodes[sketchId]?.current, node.current);
    return LayersStore._(
      isRead: isRead,
      nodes: next,
      sketches: changed ? _sketchesOf(next) : sketches,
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
    sketches: sketches,
    arrangement: arrangement ?? this.arrangement,
    compositions: compositions ?? this.compositions,
    writes: writes,
  );

  static List<StoredSketch> _sketchesOf(
    Map<Id<StoredSketch>, LayerNode> nodes,
  ) => List.unmodifiable(
    [for (final n in nodes.values) ?n.current]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
  );
}
