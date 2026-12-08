import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_recording_mode.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_trace_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_application/trip_application.dart';

/// Réconciliation plan / réalité : après un enregistrement GPS, ce mode
/// propose de remplacer la portion de route couverte par la trace, ou bien
/// de l'ajouter à la fin (comportement classique).
///
/// Le panneau côté app projette les extrémités de la trace sur la route
/// existante et passe les ancres résultantes au constructeur.
class GpsReconciliationMode extends TripMode {
  const GpsReconciliationMode(
    super.tripId, {
    required this.mobilityType,
    required this.startAnchor,
    required this.endAnchor,
    this.failure,
  });

  /// Mobilité choisie pour la trace GPS.
  final MobilityType mobilityType;

  /// Ancre projetée depuis le premier point GPS sur la route existante.
  final SectionAnchor startAnchor;

  /// Ancre projetée depuis le dernier point GPS sur la route existante.
  final SectionAnchor endAnchor;

  /// Échec du dernier envoi, affiché dans le panneau.
  final Failure? failure;

  @override
  Set<Slot> get retainedSlots => {
    gpsTraceSlot,
    searchResultMarkerSlot,
    tripReturnViewSlot,
  };

  /// Remplace la portion de route entre [startAnchor] et [endAnchor] par la
  /// trace GPS enregistrée.
  Transition confirmReplace() => _send(
        startAnchor: startAnchor,
        endAnchor: endAnchor,
      );

  /// Ajoute la trace à la fin de la route (comportement historique).
  Transition confirmAppend() => _send(
        startAnchor: const EndRouteAnchor(),
      );

  /// Retour à l'enregistrement (la trace est conservée dans le slot).
  @override
  Transition get back => Transition.to(GpsRecordingMode(tripId));

  /// On reste sur la réconciliation pendant l'envoi : l'attente du moteur
  /// suffit à le dire, et à rendre le panneau inerte.
  Transition _send({RouteAnchor? startAnchor, RouteAnchor? endAnchor}) =>
      Transition.withSlot<GpsTrace>(gpsTraceSlot, (trace) {
        if (!trace.hasSegment) return Transition.stay();

        final asked = Object();

        return Transition.stay().waiting(asked).running(
          RecordGpsTrace(
            tripId: tripId,
            mobilityType: mobilityType,
            geometry: trace.points,
            startAnchor: startAnchor,
            endAnchor: endAnchor,
          ),
          then: (current, result) {
            // Annulé ou remplacé entre-temps : on ignore cette réponse.
            if (current.busy != asked) return null;
            return result.fold(
              (failure) => Transition.to(
                GpsReconciliationMode(
                  tripId,
                  mobilityType: mobilityType,
                  startAnchor: this.startAnchor,
                  endAnchor: this.endAnchor,
                  failure: failure,
                ),
              ),
              (_) => exit.clearSlot(gpsTraceSlot),
            );
          },
        );
      });

  // Pendant la réconciliation, les gestes sont inertes.
  @override
  Transition onTap(TapGesture g) => Transition.stay();
}
