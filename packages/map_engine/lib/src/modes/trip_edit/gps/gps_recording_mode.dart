import 'package:latlong2/latlong.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_trace_slot.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_application/trip_application.dart';

/// Mode d'enregistrement GPS terrain.
///
/// Le panneau GPS (côté app) écoute le [UserLocationNotifier] et appelle
/// [addPoint] pour chaque nouvelle position. L'utilisateur peut à tout moment
/// garder la trace en calque (côté app), ou l'annuler : [discard] la jette et
/// revient au mode ouvert.
class GpsRecordingMode extends TripMode {
  const GpsRecordingMode(super.tripId);

  @override
  Set<Slot> get retainedSlots => {
    gpsTraceSlot,
    searchResultMarkerSlot,
    tripReturnViewSlot,
  };

  /// Ajoute un point GPS à la trace en cours.
  Transition addPoint(LatLng point) => Transition.update(
        gpsTraceSlot,
        (trace) => trace.add(point),
      );

  /// Annule l'enregistrement : jette la trace, retour au mode lecture.
  Transition discard() => TripMode.open(tripId)
      .clearSlot(gpsTraceSlot);

  /// Entrée dans le mode GPS : initialise une trace vide.
  static Transition start(TripId tripId) =>
      Transition.to(GpsRecordingMode(tripId))
          .and(gpsTraceSlot, const GpsTrace());

  // Pendant l'enregistrement, les gestes sont inertes.
  @override
  Transition onTap(TapGesture g) => Transition.stay();
}
