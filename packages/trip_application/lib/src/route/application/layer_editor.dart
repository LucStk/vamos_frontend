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

  /// Ils ne se touchent pas, ni bout à bout ni à un raccord, dans aucun
  /// ordre.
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

  /// Les dossiers du voyage.
  List<LayerFolder> get folders => layersRepo.arrangementOf(tripId).folders;

  /// Le dossier où est le calque [id], null s'il n'est dans aucun.
  LayerFolder? folderOf(String id) =>
      folders.where((f) => f.layers.contains(id)).firstOrNull;

  /// Range [layers] dans un nouveau dossier, en les sortant de ceux où ils
  /// étaient. Rend son id.
  String createFolder(List<String> layers) {
    final id =
        'folder-${tripId.value}-${DateTime.now().microsecondsSinceEpoch}';
    _recording(
      () => _arrange(
        folders: [
          ..._without(layers),
          LayerFolder(id: id, layers: layers),
        ],
      ),
    );
    return id;
  }

  /// Nomme le dossier [id] ; un nom vide le rend à son nom par défaut.
  void renameFolder(String id, String title) {
    final name = title.trim();
    _recording(
      () => _arrange(
        folders: [
          for (final f in folders)
            if (f.id == id)
              LayerFolder(
                id: f.id,
                title: name.isEmpty ? null : name,
                layers: f.layers,
              )
            else
              f,
        ],
      ),
    );
  }

  /// Défait le dossier [id] : ses calques restent, hors de tout dossier.
  void dropFolder(String id) => _recording(
    () => _arrange(
      folders: [
        for (final f in folders)
          if (f.id != id) f,
      ],
    ),
  );

  /// Range le calque [layer] dans le dossier [folder], ou l'en sort si
  /// [folder] est null.
  void fileInto(String layer, String? folder) => fileAllInto([layer], folder);

  /// Range les calques [layers] dans le dossier [folder], ou les en sort si
  /// [folder] est null. Un seul pas de l'historique.
  void fileAllInto(List<String> layers, String? folder) => _recording(
    () => _arrange(
      folders: [
        for (final f in _without(layers))
          if (f.id == folder)
            f.copyWith(layers: [...f.layers, ...layers])
          else
            f,
      ],
    ),
  );

  /// Range les calques dans l'ordre [ids], et met [layer] dans le dossier
  /// [folder] (null : hors de tout dossier). Un seul pas de l'historique :
  /// c'est ce que fait un calque qu'on glisse dans un dossier, ou hors de
  /// lui.
  void place(List<String> ids, String layer, String? folder) => _recording(
    () => _arrange(
      order: ids,
      folders: [
        for (final f in _without([layer]))
          if (f.id == folder) f.copyWith(layers: [...f.layers, layer]) else f,
      ],
    ),
  );

  /// Masque tous les calques du dossier [id], ou les montre tous s'ils
  /// l'étaient déjà. Comme le masquage d'un calque, ce n'est pas un pas de
  /// l'historique.
  void toggleFolderHidden(String id) => toggleAllHidden(
    folders.where((f) => f.id == id).firstOrNull?.layers ?? const [],
  );

  /// Masque tous les calques [ids], ou les montre tous s'ils l'étaient
  /// déjà. Pas un pas de l'historique.
  void toggleAllHidden(List<String> ids) {
    if (ids.isEmpty) return;
    final hidden = layersRepo.arrangementOf(tripId).hidden;
    final allHidden = ids.every(hidden.contains);
    _arrange(
      hidden: allHidden
          ? {
              for (final h in hidden)
                if (!ids.contains(h)) h,
            }
          : {...hidden, ...ids},
    );
  }

  /// Les dossiers, sans [layers] dedans.
  List<LayerFolder> _without(List<String> layers) => [
    for (final f in folders)
      if (f.layers.any(layers.contains))
        f.copyWith(
          layers: [
            for (final l in f.layers)
              if (!layers.contains(l)) l,
          ],
        )
      else
        f,
  ];

  /// Met [layers] à la suite (bout à bout ou à un raccord au milieu de l'un
  /// d'eux), chacun dans le sens qui le fait toucher ses voisins, et range la composition en haut. Null si c'est fait ; sinon,
  /// pourquoi ça ne l'est pas, et rien n'a changé.
  CompositionRefusal? compose(List<Id<StoredSketch>> layers) {
    if (layers.length < 2) return CompositionRefusal.tooFew;
    final pieces = chainedInAnyOrder(
      layers,
      (id) => keptPlans.where((p) => p.id == id).firstOrNull?.line,
    );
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

  /// Ajoute le calque [layer] à l'assemblage [composition] : ses calques et
  /// lui, remis à la suite dans l'ordre où ils se touchent. Null si c'est
  /// fait ; sinon, pourquoi ça ne l'est pas, et rien n'a changé.
  CompositionRefusal? addToComposition(
    Id<StoredComposition> composition,
    Id<StoredSketch> layer,
  ) {
    final current = layersRepo
        .compositionsOf(tripId)
        .where((c) => c.id == composition)
        .firstOrNull;
    if (current == null) return CompositionRefusal.tooFew;
    if (current.uses(layer)) return null;
    final pieces = chainedInAnyOrder([
      for (final p in current.pieces) p.layer,
      layer,
    ], (id) => keptPlans.where((p) => p.id == id).firstOrNull?.line);
    if (pieces == null) return CompositionRefusal.notChained;
    _recording(() {
      _write(
        'Assemblage',
        layersRepo.saveComposition(
          tripId,
          StoredComposition(
            id: current.id,
            title: current.title,
            pieces: pieces,
            updatedAt: DateTime.now(),
            followed: current.followed,
          ),
        ),
      );
      layersChanged();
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
  /// Rétablir font d'un geste sur eux, dossiers compris. Le masquage reste
  /// tel qu'il est.
  ///
  /// Rend la main dès les calques remis en mémoire : Annuler n'attend pas le
  /// serveur.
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
        folders: snapshot.folders,
      )),
    ];
    layersChanged();
    _write('Calques non remis', Future.wait(writes));
  }

  /// Ce que l'historique retient des calques, tels qu'ils sont.
  LayerSnapshot get _snapshot => (
    order: layersRepo.arrangementOf(tripId).order,
    compositions: [...layersRepo.compositionsOf(tripId)],
    folders: layersRepo.arrangementOf(tripId).folders,
  );

  /// Fait [change], et le confie à l'historique s'il a changé quelque chose.
  void _recording(void Function() change) {
    final before = _snapshot;
    change();
    final after = _snapshot;
    if (sameItems(before.order, after.order) &&
        sameItems(before.compositions, after.compositions) &&
        sameItems(before.folders, after.folders)) {
      return;
    }
    recordLayers(LayerStep(before: before, after: after));
  }

  /// Change le rangement, en ne touchant qu'à ce qui est donné.
  void _arrange({
    List<String>? order,
    Set<String>? hidden,
    List<LayerFolder>? folders,
  }) {
    final current = layersRepo.arrangementOf(tripId);
    _write(
      'Rangement des calques',
      layersRepo.arrange(tripId, (
        order: order ?? current.order,
        hidden: hidden ?? current.hidden,
        folders: folders ?? current.folders,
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
