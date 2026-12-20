import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:path_editor/path_editor.dart';

part 'hidden_layers.g.dart';

/// Les calques masqués d'un voyage : la carte ne les dessine pas, et on ne
/// peut pas les toucher. Gardés au serveur, avec leur ordre ; ils se
/// changent par [LayerEditor].
@Riverpod(keepAlive: true)
Set<Id<StoredSketch>> hiddenLayers(Ref ref, TripId tripId) {
  // Relu quand les plans le sont : le rangement arrive avec eux.
  ref.watch(storedSketchesProvider(tripId));
  return {
    for (final id
        in ref
            .read(routeSketchesRepositoryProvider)
            .arrangementOf(tripId)
            .hidden)
      Id<StoredSketch>(id),
  };
}

/// L'ordre des calques d'un voyage, du dessus au dessous. Gardé au serveur ;
/// il règle aussi l'ordre de dessin. Il se change par [LayerEditor].
@Riverpod(keepAlive: true)
List<String> layerOrder(Ref ref, TripId tripId) {
  ref.watch(storedSketchesProvider(tripId));
  return ref.read(routeSketchesRepositoryProvider).arrangementOf(tripId).order;
}

/// Les dossiers de calques d'un voyage. Gardés au serveur, avec l'ordre ;
/// ils se changent par [LayerEditor].
@Riverpod(keepAlive: true)
List<LayerFolder> layerFolders(Ref ref, TripId tripId) {
  ref.watch(storedSketchesProvider(tripId));
  return ref
      .read(routeSketchesRepositoryProvider)
      .arrangementOf(tripId)
      .folders;
}

/// La gestion des calques du voyage [tripId] : les ranger, les masquer, les
/// composer.
@Riverpod(keepAlive: true)
LayerEditor<TripId> layerEditor(Ref ref, TripId tripId) =>
    _AppLayerEditor(ref, tripId);

final class _AppLayerEditor with LayerEditor<TripId> {
  _AppLayerEditor(this._ref, this.tripId);

  final Ref _ref;

  final TripId tripId;

  @override
  TripId get owner => tripId;

  @override
  LayersRepository<TripId> get layersRepo =>
      _ref.read(routeSketchesRepositoryProvider);

  @override
  List<StoredSketch> get keptPlans =>
      _ref.read(storedSketchesProvider(tripId)).value ?? const [];

  @override
  void layersChanged() {
    _ref.invalidate(hiddenLayersProvider(tripId));
    _ref.invalidate(layerOrderProvider(tripId));
    _ref.invalidate(layerFoldersProvider(tripId));
    _ref.invalidate(storedCompositionsProvider(tripId));
  }

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      debugPrint('$what : échec ($error)');

  @override
  void recordLayers(LayerChange change) => _ref
      .read(tripHistoryProvider(tripId).notifier)
      .recordAfter(LayerStep.of(change));
}

/// Les calques que la barre désigne sur la carte : ceux de la ligne dont la
/// fiche est ouverte, et ceux de la sélection. La carte les épaissit.
@Riverpod(keepAlive: true)
class LayersInFocus extends _$LayersInFocus {
  @override
  Set<Id<StoredSketch>> build(TripId tripId) => const {};

  void show(Set<Id<StoredSketch>> layers) {
    if (setEquals(layers, state)) return;
    state = layers;
  }
}

/// Le recalage du tracé en cours est masqué : la carte ne le montre plus,
/// la baguette peut toujours l'appliquer.
@Riverpod(keepAlive: true)
class MatchPreviewHidden extends _$MatchPreviewHidden {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
