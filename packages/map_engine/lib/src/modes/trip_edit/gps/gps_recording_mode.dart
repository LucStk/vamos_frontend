import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_trace_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:trip_application/trip_application.dart';

/// Mode d'enregistrement GPS terrain.
///
/// Le panneau GPS (côté app) écoute le [UserLocationNotifier] et appelle
/// [addPoint] pour chaque nouvelle position. L'utilisateur peut à tout moment :
/// - **Valider** : [commit] envoie la trace au serveur (`recordGpsTrace`).
/// - **Annuler** : [discard] jette la trace et revient au mode ouvert.
class GpsRecordingMode extends TripMode {
  const GpsRecordingMode(super.tripId, {this.failure});

  /// Échec du dernier envoi, affiché dans le panneau.
  final Failure? failure;

  @override
  Set<Slot> get retainedSlots => {gpsTraceSlot, searchResultMarkerSlot};

  /// Ajoute un point GPS à la trace en cours.
  Transition addPoint(LatLng point) => Transition.update(
        gpsTraceSlot,
        (trace) => trace.add(point),
      );

  /// Annule l'enregistrement : jette la trace, retour au mode lecture.
  Transition discard() => Transition.to(TripMode.open(tripId))
      .clearSlot(gpsTraceSlot);

  /// Valide la trace enregistrée : envoie au serveur avec
  /// source = GPS_RECORDED.
  Transition commit(MobilityType mobilityType) =>
      Transition.withSlot<GpsTrace>(gpsTraceSlot, (trace) {
        if (!trace.hasSegment) return Transition.stay();

        final committing = GpsCommittingMode(tripId, this);

        return Transition.to(committing).running(
          RecordGpsTrace(
            tripId: tripId,
            mobilityType: mobilityType,
            geometry: trace.points,
            startAnchor: EndRouteAnchor(),
          ),
          then: (current, result) {
            final m = current.mode;
            if (m is! GpsCommittingMode || m.token != committing.token) {
              return null;
            }
            return result.fold(
              (failure) => Transition.to(
                GpsRecordingMode(tripId, failure: failure),
              ),
              (_) => exit.clearSlot(gpsTraceSlot),
            );
          },
        );
      });

  /// Entrée dans le mode GPS : initialise une trace vide.
  static Transition start(TripId tripId) =>
      Transition.to(GpsRecordingMode(tripId))
          .and(gpsTraceSlot, const GpsTrace());

  // Pendant l'enregistrement, les gestes sont inertes.
  @override
  Transition onTap(TapGesture g) => Transition.stay();
}

/// Mode transient pendant l'envoi de la trace au serveur.
///
/// Utilisé à la fois par [GpsRecordingMode] (envoi direct) et par
/// [GpsReconciliationMode] (remplacement d'une portion).
final class GpsCommittingMode extends TripMode {
  GpsCommittingMode(super.tripId, this.origin) : token = Object();

  /// Le mode qui a lancé l'envoi : [GpsRecordingMode] ou
  /// [GpsReconciliationMode].
  final TripMode origin;
  final Object token;

  @override
  Set<Slot> get retainedSlots => {gpsTraceSlot, searchResultMarkerSlot};

  @override
  Transition onTap(TapGesture g) => Transition.stay();
}
