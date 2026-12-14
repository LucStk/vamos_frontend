import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/application/layers_repository.dart';
import 'package:trip_application/src/route/sketch/plan_history.dart';
import 'package:trip_application/src/route/sketch/sketch_history.dart';
import 'package:trip_application/src/route/sketch/stored_composition.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

/// Pourquoi des calques ne se composent pas.
enum CompositionRefusal {
  /// Moins de deux calques.
  tooFew,

  /// Ils ne se touchent pas bout à bout, dans aucun ordre.
  notChained,
}

/// La gestion des calques d'un voyage, pris comme un tout : les ranger, les
/// masquer, en composer, choisir l'itinéraire suivi.
///
/// Comme [PlanEditor], un mixin que l'application monte en lui fournissant
/// ses dépendances. Ce qui se passe dans un calque — le dessiner, le gommer,
/// le supprimer — reste à [PlanEditor].
///
/// Les intentions sont synchrones : la mémoire du dépôt change tout de suite,
/// [layersChanged] le dit, et l'écriture part ensuite. Sauf le masquage,
/// chacune est un pas de l'historique du voyage ([TripHistory]), que
/// [recordLayers] lui confie et que [restoreLayers] rejoue.
mixin LayerEditor {
  TripId get tripId;

  LayersRepository get layersRepo;

  /// Les calques déjà lus. Une composition se décide sur eux.
  List<StoredSketch> get keptPlans;

  /// Le rangement ou les compositions ont changé : ce qui les lit doit les
  /// relire.
  void layersChanged();

  /// Signale l'échec d'une écriture, que rien n'attend.
  void reportFailure(String what, Object error, StackTrace stack);

  /// Confie [step] à l'historique du voyage, après ses écritures en cours.
  void recordLayers(LayerStep step);

  /// Les ids des calques — esquisses puis compositions — dans l'ordre où la
  /// barre les montre, du dessus au dessous.
  List<String> get orderedIds => orderedLayers(
    [
      for (final p in keptPlans) p.id.value,
      for (final c in layersRepo.compositionsOf(tripId)) c.id.value,
    ],
    layersRepo.arrangementOf(tripId).order,
    (id) => id,
  );

  /// Range les calques dans l'ordre [ids], du dessus au dessous.
  void reorder(List<String> ids) => _recording(() => _arrange(order: ids));

  /// Masque le calque [id], ou le montre s'il l'était.
  void toggleHidden(String id) {
    final hidden = layersRepo.arrangementOf(tripId).hidden;
    _arrange(
      hidden: hidden.contains(id)
          ? {
              for (final h in hidden)
                if (h != id) h,
            }
          : {...hidden, id},
    );
  }

  /// Met [layers] bout à bout, chacun dans le sens qui le fait toucher ses
  /// voisins, et range la composition en haut. Null si c'est fait ; sinon,
  /// pourquoi ça ne l'est pas, et rien n'a changé.
  CompositionRefusal? compose(List<Id<StoredSketch>> layers) {
    if (layers.length < 2) return CompositionRefusal.tooFew;
    final pieces = chainedInAnyOrder(layers, (id) {
      final plan = keptPlans.where((p) => p.id == id).firstOrNull;
      if (plan == null) return null;
      final line = plan.line;
      return (start: line.first, end: line.last);
    });
    if (pieces == null) return CompositionRefusal.notChained;

    _recording(() {
      final now = DateTime.now();
      final composition = StoredComposition(
        id: Id<StoredComposition>(
          'compo-${tripId.value}-${now.microsecondsSinceEpoch}',
        ),
        pieces: pieces,
        updatedAt: now,
      );
      final order = orderedIds;
      _write('Composition', layersRepo.saveComposition(tripId, composition));
      _arrange(order: [composition.id.value, ...order]);
    });
    return null;
  }

  /// Fait de [composition] l'itinéraire suivi ; null : plus d'itinéraire.
  void follow(Id<StoredComposition>? composition) => _recording(() {
    _write('Itinéraire', layersRepo.follow(tripId, composition));
    layersChanged();
  });

  /// Oublie la composition [id], pas ses calques.
  void dropComposition(Id<StoredComposition> id) => _recording(() {
    _write('Composition', layersRepo.removeComposition(tripId, id));
    layersChanged();
  });

  /// Remet les calques comme [snapshot] les montre : c'est ce qu'Annuler et
  /// Rétablir font d'un geste sur eux. Le masquage reste tel qu'il est.
  Future<void> restoreLayers(LayerSnapshot snapshot) async {
    final current = [...layersRepo.compositionsOf(tripId)];
    final followed = _followedIn(current);
    final kept = {for (final c in snapshot.compositions) c.id};
    final writes = <Future<void>>[
      for (final c in current)
        if (!kept.contains(c.id)) layersRepo.removeComposition(tripId, c.id),
      for (final c in snapshot.compositions)
        if (!current.any((k) => identical(k, c)))
          layersRepo.saveComposition(tripId, c),
      // Une composition réécrite ne dit pas au serveur qu'elle est suivie.
      if (_followedIn(snapshot.compositions) != followed)
        layersRepo.follow(tripId, _followedIn(snapshot.compositions)),
      layersRepo.arrange(tripId, (
        order: snapshot.order,
        hidden: layersRepo.arrangementOf(tripId).hidden,
      )),
    ];
    layersChanged();
    await Future.wait(writes);
  }

  /// Ce que l'historique retient des calques, tels qu'ils sont.
  LayerSnapshot get _snapshot => (
    order: layersRepo.arrangementOf(tripId).order,
    compositions: [...layersRepo.compositionsOf(tripId)],
  );

  /// Fait [change], et le confie à l'historique s'il a changé quelque chose.
  void _recording(void Function() change) {
    final before = _snapshot;
    change();
    final after = _snapshot;
    if (sameItems(before.order, after.order) &&
        sameItems(before.compositions, after.compositions)) {
      return;
    }
    recordLayers(LayerStep(before: before, after: after));
  }

  /// Change le rangement, en ne touchant qu'à ce qui est donné.
  void _arrange({List<String>? order, Set<String>? hidden}) {
    final current = layersRepo.arrangementOf(tripId);
    _write(
      'Rangement des calques',
      layersRepo.arrange(tripId, (
        order: order ?? current.order,
        hidden: hidden ?? current.hidden,
      )),
    );
    layersChanged();
  }

  void _write(String what, Future<void> write) => write.catchError(
    (Object e, StackTrace stack) => reportFailure(what, e, stack),
  );
}

/// La composition suivie parmi [compositions], null s'il n'y en a pas.
Id<StoredComposition>? _followedIn(List<StoredComposition> compositions) =>
    compositions.where((c) => c.followed).firstOrNull?.id;

/// [items] du dessus au dessous : ceux que l'utilisateur n'a pas encore
/// rangés, du plus récent au plus ancien, puis les autres, dans son [order].
/// [idOf] : l'id brut d'un calque, esquisse ou composition.
List<T> orderedLayers<T>(
  List<T> items,
  List<String> order,
  String Function(T item) idOf,
) {
  final rank = {for (final (i, id) in order.indexed) id: i};
  final unranked = [
    for (final p in items)
      if (!rank.containsKey(idOf(p))) p,
  ]..sort((a, b) => idOf(b).compareTo(idOf(a)));
  final ranked = [
    for (final p in items)
      if (rank.containsKey(idOf(p))) p,
  ]..sort((a, b) => rank[idOf(a)]!.compareTo(rank[idOf(b)]!));
  return [...unranked, ...ranked];
}
