import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';
import 'package:trip_map_modes/src/plan_editing/plan_dispatch.dart';

/// Ce que l'outil Lignes a en main : le premier point posé, puis le calque
/// ligne qu'il fait, le point qu'on glisse, et le point dont le menu est
/// ouvert.
final class LineTool {
  const LineTool({this.start, this.line, this.drag, this.menu});

  /// Le premier point, posé seul : pas encore un calque.
  final WorldOffset? start;

  /// Le calque ligne en cours, dès son deuxième point.
  final Id<StoredSketch>? line;

  /// Le point sous le doigt, pas encore posé.
  final LineDrag? drag;

  /// Le point touché, dont le menu est ouvert.
  final LinePoint? menu;

  LineTool copyWith({LineDrag? drag, LinePoint? menu}) =>
      LineTool(start: start, line: line, drag: drag, menu: menu);
}

/// Un point de la ligne glissé : déplacé, ou ajouté au milieu d'un segment
/// ([insert]). Il sera le point [index], en [at].
final class LineDrag {
  const LineDrag({required this.index, required this.at, this.insert = false});

  final int index;
  final WorldOffset at;
  final bool insert;

  LineDrag to(WorldOffset point) =>
      LineDrag(index: index, at: point, insert: insert);
}

/// Un point de la ligne, et où il est.
final class LinePoint {
  const LinePoint({required this.index, required this.at, required this.count});

  final int index;
  final WorldOffset at;

  /// Le nombre de points de la ligne.
  final int count;
}

/// Ce que l'outil Lignes a en main.
const lineToolSlot = Slot<LineTool>('lineTool');

/// L'outil Lignes en main : poser une ligne point par point, n'importe où.
///
/// - Toucher la carte, ou un calque, pose un point. Au deuxième, la ligne
///   est un calque ; chaque point suivant la prolonge.
/// - Glisser un point le déplace ; glisser le milieu d'un segment y ajoute
///   un point.
/// - Toucher un point ouvre son menu : le retirer, ou finir la ligne.
///
/// Glisser ailleurs déplace la carte. Comme la gomme, l'outil touche aux
/// plans gardés : ce n'est pas un `SketchToolMode`.
final class SketchLining extends TripMode {
  const SketchLining(super.tripId);

  @override
  Set<Slot> get retainedSlots => {tripReturnViewSlot};

  /// Un menu ouvert se referme d'abord ; une ligne commencée est finie
  /// ensuite.
  @override
  Transition get back => Transition.withState((st) {
    final tool = st.slots.get(lineToolSlot);
    if (tool?.menu != null) {
      return Transition.set(lineToolSlot, tool!.copyWith());
    }
    if (tool != null) return finish;
    return super.back;
  });

  @override
  Transition onTap(TapGesture g) => switch (g.hit) {
    HitObject(object: final MapLineVertex v, :final point) => _openMenu(
      v,
      point,
    ),
    HitObject(object: MapLineMidpoint()) => Transition.stay(),
    HitObject(object: MapPlanEdge() || MapPlanTip(), :final point) => _pose(
      point,
    ),
    null => _pose(g.world),
    _ => Transition.stay(),
  };

  Transition _openMenu(MapLineVertex v, WorldOffset at) =>
      Transition.update<LineTool>(
        lineToolSlot,
        (t) => t.copyWith(
          menu: LinePoint(index: v.index, at: at, count: v.count),
        ),
      );

  /// Pose un point en [point] : le premier, le deuxième qui fait le calque,
  /// ou un de plus au bout. Un menu ouvert se referme seulement.
  Transition _pose(WorldOffset point) => Transition.withState((st) {
    final tool = st.slots.get(lineToolSlot);
    if (tool?.menu != null) {
      return Transition.set(lineToolSlot, tool!.copyWith());
    }
    if (tool?.line case final line?) {
      return editingPlan(tripId, (s) => s.extendLine(line, point));
    }
    if (tool?.start case final start?) {
      final id = Id<StoredSketch>(
        'line-${tripId.value}-${DateTime.now().microsecondsSinceEpoch}',
      );
      return Transition.set(
        lineToolSlot,
        LineTool(line: id),
      ).dispatching(PlanDispatch(tripId, (s) => s.startLine(id, start, point)));
    }
    return Transition.set(lineToolSlot, LineTool(start: point));
  });

  @override
  Transition onDragStart(DragStartGesture g) => switch (g.sourceObject) {
    MapLineVertex(:final index) => _drag(LineDrag(index: index, at: g.world)),
    MapLineMidpoint(:final index) => _drag(
      LineDrag(index: index + 1, at: g.world, insert: true),
    ),
    _ => Transition.stay(),
  };

  Transition _drag(LineDrag drag) =>
      Transition.update<LineTool>(lineToolSlot, (t) => t.copyWith(drag: drag));

  @override
  Transition onDragging(DragUpdateGesture g) => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch (t.drag) {
      final d? => Transition.set(lineToolSlot, t.copyWith(drag: d.to(g.world))),
      null => null,
    },
  );

  /// Le point glissé se pose là où le doigt se lève.
  @override
  Transition onDragEnd(DragEndGesture g) => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch ((t.line, t.drag)) {
      (final line?, final d?) =>
        Transition.set(lineToolSlot, t.copyWith()).dispatching(
          PlanDispatch(
            tripId,
            (s) => d.insert
                ? s.insertLinePoint(line, d.index, g.world)
                : s.moveLinePoint(line, d.index, g.world),
          ),
        ),
      _ => null,
    },
  );

  @override
  Transition onDragCancel(DragCancelGesture g) =>
      Transition.update<LineTool>(lineToolSlot, (t) => t.copyWith());

  /// Retire le point [point] de la ligne. Il ne reste alors qu'un point ou
  /// moins : le calque disparaît, et la ligne est finie.
  Transition removePoint(LinePoint point) => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch (t.line) {
      final line? =>
        Transition.set(
          lineToolSlot,
          point.count <= 2 ? null : t.copyWith(),
        ).dispatching(
          PlanDispatch(tripId, (s) => s.removeLinePoint(line, point.index)),
        ),
      null => null,
    },
  );

  /// Finit la ligne en cours : le prochain point en commence une autre.
  Transition get finish => Transition.set(lineToolSlot, null);
}
