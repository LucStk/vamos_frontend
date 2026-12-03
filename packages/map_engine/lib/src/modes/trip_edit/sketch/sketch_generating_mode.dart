import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:map_engine/src/plan_editing/plan_dispatch.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_edition_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_preview_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_tool_mode.dart';
import 'package:trip_application/trip_application.dart';

/// Un calcul d'itinéraire en cours : les gestes n'y font rien, et la scène
/// comme le panneau montrent qu'on attend.
///
/// Pas de constructeur `const`, et c'est voulu : deux calculs successifs sont
/// deux instances distinctes, et c'est cette identité qui dit si une réponse
/// est encore attendue. Un jeton séparé ne dirait rien de plus.
final class SketchGenerating extends SketchToolMode {
  SketchGenerating(super.tripId);

  @override
  Set<Slot> get retainedSlots => {searchResultMarkerSlot};

  /// Quitter pendant le calcul : sa réponse sera ignorée, la proposition qu'il
  /// crée est abandonnée (l'abandon passe après lui dans la file du trip).
  @override
  Transition get closeTool =>
      super.closeTool.running(DiscardSketchPreview(tripId: tripId));

  // Gestes inertes. Surcharge `onTap` si `TripMode` sort vers Explore,
  // comme tu l'as fait dans `TripValidatingMode`.
  @override
  Transition onTap(TapGesture g) => Transition.stay();

  /// Calcule l'itinéraire du tracé en cours, sans toucher à la route, puis
  /// ouvre [SketchPreviewing]. En cas d'échec, retour au tracé. Depuis
  /// [SketchEdition] comme depuis [SketchPreviewing] (autre prévisualisation,
  /// avec d'autres options).
  ///
  /// [directRoute] : voir [previewTrace].
  static Transition preview(
    TripId tripId,
    MobilityType mobilityType, {
    bool directRoute = false,
  }) => withPlan(tripId, (sketch) {
    final draft = sketch.draft;
    if (draft == null || !draft.hasSegment) return Transition.stay();
    return previewTrace(tripId, draft, mobilityType, directRoute: directRoute);
  });

  /// Idem pour un tracé donné, que l'engine adopte : on y revient si l'on
  /// abandonne l'aperçu.
  ///
  /// [directRoute] : les points du tracé sont les passages d'un vrai calcul
  /// d'itinéraire (route générée vers un point), et non un tracé dessiné à
  /// coller au réseau. [SketchPreviewing] s'en souvient pour recalculer.
  static Transition previewTrace(
    TripId tripId,
    SketchDraft draft,
    MobilityType mobilityType, {
    bool directRoute = false,
  }) {
    final generating = SketchGenerating(tripId);

    return Transition.to(generating)
        .dispatching(PlanDispatch(tripId, (s) => s.adopt(draft)))
        .running(
          PreviewSketch(
            tripId: tripId,
            mobilityType: mobilityType,
            sketch: draft,
            directRoute: directRoute,
          ),
          then: (current, result) {
            // Annulé ou remplacé entre-temps : on ignore cette réponse.
            if (!identical(current.mode, generating)) return null;
            return result.fold(
              // Retour au tracé, avec la raison de l'échec.
              (failure) => Transition.to(
                SketchEdition(tripId),
              ).dispatching(PlanDispatch(tripId, (s) => s.fail(failure))),
              (preview) => Transition.to(
                SketchPreviewing(
                  tripId,
                  preview: preview,
                  directRoute: directRoute,
                ),
              ),
            );
          },
        );
  }
}
