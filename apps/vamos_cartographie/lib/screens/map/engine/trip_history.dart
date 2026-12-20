import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_store.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:path_editor/path_editor.dart';

/// L'historique d'un voyage en édition, monté.
///
/// Tout ce qu'il fait est dans `TripHistory` (`trip_application`) : ici on ne
/// lui donne que les éditeurs qui savent rejouer ses pas. La barre d'outils
/// le lit pour Annuler et Rétablir.
final tripHistoryProvider =
    NotifierProvider.family<TripHistoryNotifier, TripEditHistory, TripId>(
      TripHistoryNotifier.new,
    );

class TripHistoryNotifier extends Notifier<TripEditHistory>
    with HistoryRunner<EditStep>, TripHistory {
  TripHistoryNotifier(this.tripId);

  final TripId tripId;

  @override
  TripEditHistory build() {
    // Annuler / Rétablir ne valent que dans l'édition : la lecture, ou un
    // autre voyage, ne doivent pas y revenir plus tard.
    ref.listen(mapModeProvider, (_, next) {
      if (!_editing(next)) forget();
    });
    return const TripEditHistory.empty();
  }

  static bool _editing(AppMode mode) =>
      mode is TripMode && mode is! TripReadyMode && mode is! TripLoadingMode;

  /// Hors de l'édition, rien ne se retient : un titre changé en lecture ne
  /// doit pas s'annuler une fois l'édition ouverte.
  @override
  void record(EditStep step) {
    if (_editing(ref.read(mapModeProvider))) super.record(step);
  }

  @override
  Future<void> replaySketch(SketchStep step, {required bool back}) => ref
      .read(sketchEditorProvider(tripId).notifier)
      .replaySketch(step, back: back);

  // Les pins et les étapes se remettent tout de suite, ici ; le serveur suit,
  // dans leur file, et un refus les fait revenir. Annuler ne l'attend pas :
  // c'est ce qui rend Annuler et Rétablir optimistes.

  @override
  Future<void> movePin(PinId pin, LatLng to) async =>
      unawaited(ref.read(pinStoreProvider(tripId).notifier).movePin(pin, to));

  @override
  Future<void> restoreLayers(LayerSnapshot snapshot) =>
      ref.read(layerEditorProvider(tripId)).restoreLayers(snapshot);

  @override
  Future<void> setWaypoint(WaypointFields waypoint) async => unawaited(
    ref
        .read(waypointStoreProvider(tripId).notifier)
        .updateWaypoint(WaypointPatchModel.fromFields(waypoint)),
  );

  @override
  Future<void> setPinText(PinId pin, PinText text) async => unawaited(
    ref
        .read(pinStoreProvider(tripId).notifier)
        .editPin(
          pin,
          title: text.title,
          description: text.description,
          kind: text.kind,
        ),
  );

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      debugPrint('$what : $error\n$stack');
}
