import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';
import 'package:trip_map_modes/src/plan_editing/plan_dispatch.dart';

/// Ce que l'outil Lignes a en main : le premier point d'une ligne à
/// venir, le point qu'on glisse, et le point dont le menu est ouvert.
final class LineTool {
  const LineTool({this.start, this.drag, this.menu});

  /// Le premier point, posé seul : pas encore un calque.
  final WorldOffset? start;

  /// Le point sous le doigt, pas encore posé.
  final LineDrag? drag;

  /// Le point touché, dont le menu est ouvert.
  final LinePoint? menu;
}

/// Un point d'une ligne glissé : déplacé, ou ajouté au milieu d'un segment
/// ([insert]). Il sera le point [index] de la ligne [line], en [at].
final class LineDrag {
  const LineDrag({
    required this.line,
    required this.index,
    required this.at,
    this.insert = false,
  });

  final Id<StoredSketch> line;
  final int index;
  final WorldOffset at;
  final bool insert;

  LineDrag to(WorldOffset point) =>
      LineDrag(line: line, index: index, at: point, insert: insert);
}

/// Un point d'une ligne, et où il est.
final class LinePoint {
  const LinePoint({required this.line, required this.index, required this.at});

  final Id<StoredSketch> line;
  final int index;
  final WorldOffset at;
}

/// Ce que l'outil Lignes a en main.
const lineToolSlot = Slot<LineTool>('lineTool');

/// L'outil Lignes en main : poser des lignes, n'importe où, et reprendre
/// celles qui sont posées.
///
/// - Toucher la carte, ou un calque, pose le premier point d'une ligne ; le
///   toucher suivant pose le second, et la ligne est un calque.
/// - Les points de chaque ligne se glissent, départ et arrivée compris ;
///   glisser le milieu d'un segment y ajoute un point.
/// - Toucher un point ouvre son menu, pour le supprimer.
///
/// Glisser ailleurs déplace la carte. Comme la gomme, l'outil touche aux
/// plans gardés : ce n'est pas un `SketchToolMode`.
final class SketchLining extends TripMode {
  const SketchLining(super.tripId);

  @override
  Set<Slot> get retainedSlots => {tripReturnViewSlot};

  /// Un menu ouvert ou un premier point posé s'abandonnent d'abord.
  @override
  Transition get back => Transition.withState(
    (st) => st.slots.get(lineToolSlot) != null
        ? Transition.set(lineToolSlot, null)
        : super.back,
  );

  @override
  Transition onTap(TapGesture g) => switch (g.hit) {
    HitObject(
      object: MapLineVertex(:final planId, :final index),
      :final point,
    ) =>
      Transition.set(
        lineToolSlot,
        LineTool(
          menu: LinePoint(line: planId, index: index, at: point),
        ),
      ),
    HitObject(object: MapLineMidpoint()) => Transition.stay(),
    HitObject(object: MapPlanEdge() || MapPlanTip(), :final point) => _pose(
      point,
    ),
    null => _pose(g.world),
    _ => Transition.stay(),
  };

  /// Pose le premier point d'une ligne, ou le second qui en fait un calque.
  /// Un menu ouvert se referme seulement.
  Transition _pose(WorldOffset point) => Transition.withState((st) {
    final tool = st.slots.get(lineToolSlot);
    if (tool?.start case final start?) {
      final id = Id<StoredSketch>(
        'line-${tripId.value}-${DateTime.now().microsecondsSinceEpoch}',
      );
      return Transition.set(
        lineToolSlot,
        null,
      ).dispatching(PlanDispatch(tripId, (s) => s.startLine(id, start, point)));
    }
    return Transition.set(
      lineToolSlot,
      tool?.menu != null ? null : LineTool(start: point),
    );
  });

  @override
  Transition onDragStart(DragStartGesture g) => switch (g.sourceObject) {
    MapLineVertex(:final planId, :final index) => _drag(
      LineDrag(line: planId, index: index, at: g.world),
    ),
    MapLineMidpoint(:final planId, :final index) => _drag(
      LineDrag(line: planId, index: index + 1, at: g.world, insert: true),
    ),
    _ => Transition.stay(),
  };

  /// Saisir un point abandonne un premier point posé et un menu ouvert.
  Transition _drag(LineDrag drag) =>
      Transition.set(lineToolSlot, LineTool(drag: drag));

  @override
  Transition onDragging(DragUpdateGesture g) => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch (t.drag) {
      final d? => Transition.set(lineToolSlot, LineTool(drag: d.to(g.world))),
      null => null,
    },
  );

  /// Le point glissé se pose là où le doigt se lève.
  @override
  Transition onDragEnd(DragEndGesture g) => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch (t.drag) {
      final d? => Transition.set(lineToolSlot, null).dispatching(
        PlanDispatch(
          tripId,
          (s) => d.insert
              ? s.insertLinePoint(d.line, d.index, g.world)
              : s.moveLinePoint(d.line, d.index, g.world),
        ),
      ),
      null => null,
    },
  );

  @override
  Transition onDragCancel(DragCancelGesture g) =>
      Transition.set(lineToolSlot, null);

  /// Supprime le point [point] de sa ligne. Avec moins de deux points, la
  /// ligne disparaît.
  Transition removePoint(LinePoint point) =>
      Transition.set(lineToolSlot, null).dispatching(
        PlanDispatch(tripId, (s) => s.removeLinePoint(point.line, point.index)),
      );
}
