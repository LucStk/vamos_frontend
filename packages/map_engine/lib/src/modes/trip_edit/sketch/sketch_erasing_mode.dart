import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/plan_editing/plan_dispatch.dart';

/// La gomme en main : le doigt efface les tracés gardés là où il frotte, et
/// le trou se recoud.
///
/// Un doigt posé sur un tracé gardé saisit la gomme (`MapEraser`) et frotte
/// de là ; posé ailleurs, il déplace la carte. L'effacement se voit en
/// direct, la gomme sous le doigt, et ne va sur l'appareil qu'au lever.
///
/// Pas un `SketchToolMode` : la gomme touche aux plans gardés, donc le tracé
/// du crayon doit quitter la mémoire. Il sera relu du disque au besoin.
final class SketchErasing extends TripMode {
  const SketchErasing(super.tripId);

  /// La taille de la gomme sous le doigt.
  static const radiusPx = 16.0;

  @override
  Set<Slot> get retainedSlots => {tripReturnViewSlot};

  @override
  Transition onDragStart(DragStartGesture g) => _rub([
    g.pressPosition.world,
    g.world,
  ]);

  @override
  Transition onDragging(DragUpdateGesture g) => _rub([g.world]);

  @override
  Transition onDragEnd(DragEndGesture g) =>
      editingPlan(tripId, (s) => s.endRub());

  @override
  Transition onDragCancel(DragCancelGesture g) =>
      editingPlan(tripId, (s) => s.cancelRub());

  /// Un simple appui efface ce qui est sous le doigt.
  @override
  Transition onTap(TapGesture g) => Transition.stay().dispatching(
    RubDispatch(tripId, [g.world], radiusPx: radiusPx, lifts: true),
  );

  Transition _rub(List<WorldOffset> points) => Transition.stay().dispatching(
    RubDispatch(tripId, points, radiusPx: radiusPx),
  );
}
