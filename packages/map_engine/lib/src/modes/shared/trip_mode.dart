import 'package:map_engine/map_engine.dart';
import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/app_mode.dart';
import 'package:map_engine/src/modes/shared/commands/camera_command.dart';
import 'package:map_engine/src/modes/shared/commands/trip_entry.dart';
import 'package:map_engine/src/modes/shared/slots/pending_waypoint_slot.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_mobility_slot.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';
import 'package:map_engine/src/modes/trip/trip_loading_mode.dart';
import 'package:map_engine/src/modes/trip/trip_ready_mode.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:trip_application/trip_application.dart';

abstract class TripMode extends AppMode {
  const TripMode(this.tripId);
  final TripId tripId;
  @override
  Set<Slot> get retainedSlots => const {
    selectionSlot,
    searchResultMarkerSlot,
    // Le choix de mobilité survit à la sortie de l'outil : on trace souvent
    // plusieurs traits de suite dans la même.
    sketchMobilitySlot,
    // Un déplacement posé du doigt attend sa confirmation : il ne doit pas
    // être perdu de vue en passant par un outil et en revenant.
    pendingWaypointSlot,
  };

  /// Retour à la lecture du trip (modifiable), sans outil ni panneau ouvert :
  /// sortie de l'édition ([TripEditMode]) ou d'une sélection de portion de
  /// route (`SelectRouteMode`, `PortionPreviewMode`), ouverte depuis la lecture.
  Transition get exit => Transition.to(TripReadyMode(tripId, readOnly: false));

  /// Sortie d'un outil, d'une action contextuelle ou d'un panneau : on
  /// retrouve la lecture du trip sans rien d'ouvert. C'est la destination de
  /// la croix du panneau et du retour.
  ///
  /// Un mode qui tient une proposition non validée (aperçu, calcul en cours)
  /// la surcharge pour l'abandonner en partant.
  Transition get closeTool => exit;

  @override
  Transition get back => closeTool;

  /// Ouvre le trip, sans rien de sélectionné : une sélection restée de la
  /// dernière visite ne doit pas revenir.
  ///
  /// [showInfo] l'ouvre au contraire sur sa fiche (la sélection porte le trip
  /// lui-même) : c'est le cas depuis sa carte résumé, en exploration.
  ///
  /// [focus] cadre la caméra sur le voyage une fois chargé ([FocusTrip]) :
  /// c'est le cas quand on arrive d'ailleurs (clic sur la carte, voyage
  /// choisi dans un profil), là où la carte ne montre pas encore le voyage.
  /// On le laisse à `false` pour un simple retour à la lecture (sortie
  /// d'édition, d'un outil), qui ne doit pas rebouger la vue.
  static Transition open(
    TripId id, {
    bool focus = false,
    bool showInfo = false,
  }) =>
      Transition.to(TripLoadingMode(id)).running<TripEntry>(
        ResolveTripEntry(id),
        then: (current, entry) {
          final next = switch (entry) {
            TripReady(:final readOnly) => Transition.to(
              TripReadyMode(id, readOnly: readOnly),
            ),
            TripUnavailable _ => Transition.to(
              TripLoadingMode(id, failed: true),
            ),
          };
          // Aucune fiche d'ouverte en arrivant (ni jour, ni morceau, ni
          // étape), sauf celle du trip si on la demande : sa sélection
          // l'ouvre.
          final opened = next
              .and<MapObject>(selectionSlot, showInfo ? MapTrip(id) : null)
              // Le crayon part dans la modalité du dernier tracé de la route,
              // celle que montre son arrivée — mais seulement à défaut : cette
              // branche repasse à chaque retour à la lecture (sortie d'outil
              // comprise) et ne doit pas effacer un choix fait entre-temps.
              .and(
                sketchMobilitySlot,
                current.slots.get(sketchMobilitySlot) ??
                    (entry is TripReady ? entry.lastMobility : null),
              );
          return focus ? opened.running(FocusTrip(id)) : opened;
        },
      );
}
