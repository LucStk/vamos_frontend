import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/same_items.dart';
import 'package:path_editor/src/domain/stored_composition.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layer_tree.dart';
import 'package:path_editor/src/layers/layers_repository.dart';

/// Pourquoi des calques ne se composent pas.
enum CompositionRefusal {
  /// Moins de deux calques.
  tooFew,

  /// Ils ne se touchent pas, ni bout à bout ni à un raccord, dans aucun
  /// ordre.
  notChained,
}

/// Ce que l'historique retient des calques pris comme un tout : leur ordre,
/// et les compositions avec celle qui est suivie.
///
/// Pas le masquage : montrer ou cacher un calque, c'est de l'affichage, et
/// Annuler ne doit pas y revenir.
typedef LayerSnapshot = ({
  List<String> order,
  List<StoredComposition> compositions,
  List<LayerFolder> folders,
});

/// Un geste sur les calques — les ranger, en composer, en suivre un, en
/// oublier une composition : leur photo avant, et après.
typedef LayerChange = ({LayerSnapshot before, LayerSnapshot after});

/// La gestion des calques d'un propriétaire [K] (un voyage, pour l'app), pris
/// comme un tout : les ranger, les masquer, en composer, choisir
/// l'itinéraire suivi.
///
/// Comme `PlanEditor`, un mixin que l'application monte en lui fournissant
/// ses dépendances. Ce qui se passe dans un calque — le dessiner, le gommer,
/// le supprimer — reste à `PlanEditor`.
///
/// Les intentions sont synchrones : la mémoire du dépôt change tout de suite,
/// [layersChanged] le dit, et l'écriture part ensuite. Sauf le masquage,
/// chacune est un pas de l'historique, que [recordLayers] lui confie et que
/// [restoreLayers] rejoue. L'historique n'est pas ici : celui qui monte
/// l'éditeur le fournit.
mixin LayerEditor<K> {
  /// À qui sont les calques.
  K get owner;

  LayersRepository<K> get layersRepo;

  /// Les calques déjà lus. Une composition se décide sur eux.
  List<StoredSketch> get keptPlans;

  /// Le rangement ou les compositions ont changé : ce qui les lit doit les
  /// relire.
  void layersChanged();

  /// Signale l'échec d'une écriture, que rien n'attend.
  void reportFailure(String what, Object error, StackTrace stack);

  /// Confie [change] à l'historique, après ses écritures en cours.
  void recordLayers(LayerChange change);

  /// Les ids des calques — esquisses puis compositions — dans l'ordre où la
  /// barre les montre, du dessus au dessous.
  List<String> get orderedIds => orderedLayers(
    [
      for (final p in keptPlans) p.id.value,
      for (final c in layersRepo.compositionsOf(owner)) c.id.value,
    ],
    layersRepo.arrangementOf(owner).order,
    (id) => id,
  );

  /// Range les calques dans l'ordre [ids], du dessus au dessous.
  void reorder(List<String> ids) => _recording(() => _arrange(order: ids));

  /// Masque le calque [id], ou le montre s'il l'était.
  void toggleHidden(String id) {
    final hidden = layersRepo.arrangementOf(owner).hidden;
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
  List<LayerFolder> get folders => layersRepo.arrangementOf(owner).folders;

  /// Le dossier où est le calque [id], null s'il n'est dans aucun.
  LayerFolder? folderOf(String id) =>
      folders.where((f) => f.layers.contains(id)).firstOrNull;

  /// Range [layers] dans un nouveau dossier, en les sortant de ceux où ils
  /// étaient. Rend son id.
  String createFolder(List<String> layers) {
    final id = 'folder-$owner-${DateTime.now().microsecondsSinceEpoch}';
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
    final hidden = layersRepo.arrangementOf(owner).hidden;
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
        id: Id<StoredComposition>('compo-$owner-${now.microsecondsSinceEpoch}'),
        pieces: pieces,
        updatedAt: now,
      );
      final order = orderedIds;
      _write('Composition', layersRepo.saveComposition(owner, composition));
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
        .compositionsOf(owner)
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
          owner,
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
    _write('Itinéraire', layersRepo.follow(owner, composition));
    layersChanged();
  });

  /// Fait ce qu'un glisser a décidé ([LayerTree.dropBefore], [dropInto]).
  /// Null si c'est fait ; sinon, pourquoi l'assemblage ne le prend pas, et
  /// rien n'a changé.
  CompositionRefusal? apply(LayerMove move) {
    switch (move) {
      case NoMove():
        break;
      case Reorder(:final ids):
        reorder(ids);
      case Place(:final ids, :final layer, :final folder):
        place(ids, layer, folder);
      case FileInto(:final layer, :final folder):
        fileInto(layer, folder);
      case JoinComposition(:final composition, :final sketch):
        return addToComposition(composition, sketch);
    }
    return null;
  }

  /// Défait les dossiers et les assemblages de [rows] et de ce qui est sous
  /// eux. Rend les calques (esquisses) qu'ils touchent, que
  /// `PlanAction.dropPlans` supprime, et ce qui a changé ici, à lui passer
  /// pour qu'il range le tout en un seul pas. Sans calque à supprimer, le pas
  /// est rangé ici, et [change] est null.
  ({List<Id<StoredSketch>> sketches, LayerChange? change}) dropBranches(
    LayerTree tree,
    List<LayerRow> rows,
  ) {
    final sketches = [for (final p in tree.sketchesUnder(rows)) p.id];
    final compositions = {
      for (final r in rows)
        for (final s in tree.subtree(r))
          if (s.item case final StoredComposition c) c.id,
    };
    final folders = {
      for (final r in rows)
        if (r.item case final LayerFolder f) f.id,
    };
    void drop() {
      for (final id in compositions) {
        _write('Composition', layersRepo.removeComposition(owner, id));
      }
      if (folders.isNotEmpty) {
        // Les dossiers vidés partent avec ce qu'ils gardaient.
        _arrange(
          folders: [
            for (final f in this.folders)
              if (!folders.contains(f.id)) f,
          ],
        );
      }
      if (compositions.isNotEmpty) layersChanged();
    }

    if (sketches.isEmpty) {
      _recording(drop);
      return (sketches: sketches, change: null);
    }
    return (sketches: sketches, change: _changing(drop));
  }

  /// Oublie la composition [id], pas ses calques.
  void dropComposition(Id<StoredComposition> id) => _recording(() {
    _write('Composition', layersRepo.removeComposition(owner, id));
    layersChanged();
  });

  /// Remet les calques comme [snapshot] les montre : c'est ce qu'Annuler et
  /// Rétablir font d'un geste sur eux, dossiers compris. Le masquage reste
  /// tel qu'il est.
  ///
  /// Rend la main dès les calques remis en mémoire : Annuler n'attend pas le
  /// serveur.
  Future<void> restoreLayers(LayerSnapshot snapshot) async {
    final current = [...layersRepo.compositionsOf(owner)];
    final followed = _followedIn(current);
    final kept = {for (final c in snapshot.compositions) c.id};
    final writes = <Future<void>>[
      for (final c in current)
        if (!kept.contains(c.id)) layersRepo.removeComposition(owner, c.id),
      for (final c in snapshot.compositions)
        if (!current.any((k) => identical(k, c)))
          layersRepo.saveComposition(owner, c),
      // Une composition réécrite ne dit pas au serveur qu'elle est suivie.
      if (_followedIn(snapshot.compositions) != followed)
        layersRepo.follow(owner, _followedIn(snapshot.compositions)),
      layersRepo.arrange(owner, (
        order: snapshot.order,
        hidden: layersRepo.arrangementOf(owner).hidden,
        folders: snapshot.folders,
      )),
    ];
    layersChanged();
    _write('Calques non remis', Future.wait(writes));
  }

  /// Ce que l'historique retient des calques, tels qu'ils sont.
  LayerSnapshot get _snapshot => (
    order: layersRepo.arrangementOf(owner).order,
    compositions: [...layersRepo.compositionsOf(owner)],
    folders: layersRepo.arrangementOf(owner).folders,
  );

  /// Fait [change], et le confie à l'historique s'il a changé quelque chose.
  void _recording(void Function() change) {
    if (_changing(change) case final done?) recordLayers(done);
  }

  /// Fait [change], et rend ce qu'il a changé ; null s'il n'a rien changé.
  LayerChange? _changing(void Function() change) {
    final before = _snapshot;
    change();
    final after = _snapshot;
    if (sameItems(before.order, after.order) &&
        sameItems(before.compositions, after.compositions) &&
        sameItems(before.folders, after.folders)) {
      return null;
    }
    return (before: before, after: after);
  }

  /// Change le rangement, en ne touchant qu'à ce qui est donné.
  void _arrange({
    List<String>? order,
    Set<String>? hidden,
    List<LayerFolder>? folders,
  }) {
    final current = layersRepo.arrangementOf(owner);
    _write(
      'Rangement des calques',
      layersRepo.arrange(owner, (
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
