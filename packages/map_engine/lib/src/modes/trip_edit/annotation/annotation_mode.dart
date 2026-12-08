import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/annotation/annotation_command.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_application/trip_application.dart';

/// Slot pour la position de l'annotation en cours de création.
final annotationPointSlot = Slot<WorldOffset>('annotationPoint');

/// Mode de création d'une annotation de terrain.
///
/// L'utilisateur tape sur la carte pour placer un point, choisit le type
/// dans le panneau, puis confirme. Une annotation de type segment (deux
/// points formant une ligne) sera supportée plus tard.
class AnnotationMode extends TripMode {
  const AnnotationMode(
    super.tripId, {
    this.selectedType = AnnotationType.hazard,
    this.description = '',
    this.failure,
  });

  final AnnotationType selectedType;
  final String description;
  final Failure? failure;

  @override
  Set<Slot> get retainedSlots => {
    annotationPointSlot,
    searchResultMarkerSlot,
    tripReturnViewSlot,
  };

  /// Changer le type d'annotation sélectionné.
  Transition selectType(AnnotationType type) => Transition.to(
    AnnotationMode(
      tripId,
      selectedType: type,
      description: description,
    ),
  );

  /// Mettre à jour la description.
  Transition setDescription(String desc) => Transition.to(
    AnnotationMode(
      tripId,
      selectedType: selectedType,
      description: desc,
    ),
  );

  /// Confirmer la création de l'annotation.
  Transition confirm() => Transition.withSlot<WorldOffset>(
    annotationPointSlot,
    (point) => Transition.run(
      CreateAnnotation(
        tripId: tripId,
        annotationType: selectedType,
        point: point,
        description: description,
      ),
      then: (_, result) => result.fold(
        (failure) => Transition.to(AnnotationMode(
          tripId,
          selectedType: selectedType,
          description: description,
          failure: failure,
        )),
        (_) => Transition.to(TripEditMode(tripId))
            .clearSlot(annotationPointSlot),
      ),
    ),
  );

  @override
  Transition get back => Transition.to(TripEditMode(tripId))
      .clearSlot(annotationPointSlot);

  @override
  Transition onTap(TapGesture g) {
    // Poser le point de l'annotation sur la carte.
    return Transition.set(annotationPointSlot, g.world);
  }
}
