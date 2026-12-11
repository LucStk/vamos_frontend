import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/domain_features/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';

/// L'historique d'un voyage en édition, monté.
///
/// Tout ce qu'il fait est dans `TripHistory` (`trip_application`) : ici on ne
/// lui donne que les éditeurs qui savent rejouer ses pas. La barre d'outils
/// le lit pour Annuler et Rétablir.
final tripHistoryProvider =
    NotifierProvider.family<TripHistoryNotifier, PlanHistory, TripId>(
      TripHistoryNotifier.new,
    );

class TripHistoryNotifier extends Notifier<PlanHistory>
    with HistoryRunner<EditStep>, TripHistory {
  TripHistoryNotifier(this.tripId);

  final TripId tripId;

  @override
  PlanHistory build() {
    // Annuler / Rétablir ne valent que dans l'édition : la lecture, ou un
    // autre voyage, ne doivent pas y revenir plus tard.
    ref.listen(mapModeProvider, (_, next) {
      if (next is! TripMode ||
          next is TripReadyMode ||
          next is TripLoadingMode) {
        forget();
      }
    });
    return const PlanHistory.empty();
  }

  @override
  Future<void> replayPlan(PlanStep step, {required bool back}) => ref
      .read(planStoreProvider(tripId).notifier)
      .replayPlan(step, back: back);

  @override
  Future<void> movePin(PinId pin, LatLng to) =>
      ref.read(pinStoreProvider(tripId).notifier).movePin(pin, to);

  @override
  Future<void> restoreLayers(LayerSnapshot snapshot) =>
      ref.read(layerEditorProvider(tripId)).restoreLayers(snapshot);

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      debugPrint('$what : $error\n$stack');
}
