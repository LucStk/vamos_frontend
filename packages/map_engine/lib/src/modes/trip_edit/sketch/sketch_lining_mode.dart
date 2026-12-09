import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/plan_editing/plan_dispatch.dart';
import 'package:trip_application/trip_application.dart';

/// Une ligne en cours : partie du point [from] du calque [planId], puis ses
/// jointures, dans l'ordre.
final class LineDraft {
  const LineDraft({
    required this.planId,
    required this.from,
    this.joints = const [],
  });

  final Id<StoredSketch> planId;
  final WorldOffset from;
  final List<WorldOffset> joints;

  /// La ligne, une jointure de plus en [point].
  LineDraft joined(WorldOffset point) =>
      LineDraft(planId: planId, from: from, joints: [...joints, point]);
}

/// La ligne que l'outil Lignes est en train de tirer.
const lineDraftSlot = Slot<LineDraft>('lineDraft');

/// L'outil Lignes en main : tirer une ligne droite depuis un sketch gardé,
/// jusqu'à un point de la carte ou une autre portion de sketch. La ligne est
/// un calque neuf : le sketch d'où elle part ne change pas.
///
/// - Toucher un sketch y accroche le départ.
/// - Toucher la carte ajoute une jointure : la ligne devient une multiligne.
/// - Toucher un sketch, quel qu'il soit, y accroche l'arrivée.
/// - [finish] arrête la ligne à sa dernière jointure, libre.
///
/// Glisser déplace la carte. Comme la gomme, l'outil touche aux plans
/// gardés : ce n'est pas un `SketchToolMode`.
final class SketchLining extends TripMode {
  const SketchLining(super.tripId);

  @override
  Set<Slot> get retainedSlots => {tripReturnViewSlot};

  /// Une ligne commencée : le retour l'abandonne d'abord.
  @override
  Transition get back => Transition.withState(
    (st) => st.slots.get(lineDraftSlot) != null
        ? Transition.set(lineDraftSlot, null)
        : super.back,
  );

  @override
  Transition onTap(TapGesture g) => switch (g.hit) {
    HitObject(object: final MapPlanEdge edge, :final point) => _onPlan(
      edge.planId,
      point,
    ),
    HitObject(object: final MapPlanTip tip, :final point) => _onPlan(
      tip.planId,
      point,
    ),
    null => Transition.update(lineDraftSlot, (d) => d.joined(g.world)),
    _ => Transition.stay(),
  };

  Transition _onPlan(Id<StoredSketch> planId, WorldOffset point) =>
      Transition.withState((st) {
        final draft = st.slots.get(lineDraftSlot);
        if (draft == null) {
          return Transition.set(
            lineDraftSlot,
            LineDraft(planId: planId, from: point),
          );
        }
        return _drawn(draft, end: (planId: planId, point: point));
      });

  /// Arrête la ligne en cours à sa dernière jointure. Sans jointure, rien à
  /// tirer : elle est abandonnée.
  Transition get finish => Transition.withSlot<LineDraft>(
    lineDraftSlot,
    (draft) => draft.joints.isEmpty
        ? Transition.set(lineDraftSlot, null)
        : _drawn(draft),
  );

  Transition _drawn(
    LineDraft draft, {
    ({Id<StoredSketch> planId, WorldOffset point})? end,
  }) => Transition.set(lineDraftSlot, null).dispatching(
    PlanDispatch(
      tripId,
      (s) => s.drawLine(
        planId: draft.planId,
        from: draft.from,
        joints: draft.joints,
        end: end,
      ),
    ),
  );
}
