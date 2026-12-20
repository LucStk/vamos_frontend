import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';
import 'package:trip_map_modes/src/sketch_editing/sketch_dispatch.dart';
import 'package:path_editor/path_editor.dart';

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
///
/// Un bout ([tip]) est attiré par ce qu'il survole : une autre ligne, un
/// calque, la route, un pin. Sur le bout d'une autre ligne ([onto]), le
/// lâcher joint les deux lignes, si elles ont la même mobilité.
final class LineDrag {
  const LineDrag({
    required this.line,
    required this.index,
    required this.at,
    this.insert = false,
    this.tip = false,
    this.onto,
  });

  final Id<StoredSketch> line;
  final int index;
  final WorldOffset at;
  final bool insert;
  final bool tip;
  final LinePoint? onto;

  LineDrag to(WorldOffset point, {LinePoint? onto}) => LineDrag(
    line: line,
    index: index,
    at: point,
    insert: insert,
    tip: tip,
    onto: onto,
  );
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

/// Reprendre une ligne posée en glissant ses points : l'outil Lignes le fait
/// pour tous ses points, l'édition sans outil pour ses bouts, et pour tous
/// ceux de la ligne désignée.
mixin LineReshaping on TripMode {
  /// Ce que saisir [object] en [at] met sous le doigt : un point, un
  /// milieu de segment, ou rien.
  static LineTool? grabbed(MapObject object, WorldOffset at) =>
      switch (object) {
        MapLineVertex(:final sketchId, :final index, :final tip) => LineTool(
          drag: LineDrag(line: sketchId, index: index, at: at, tip: tip),
        ),
        MapLineMidpoint(:final sketchId, :final index) => LineTool(
          drag: LineDrag(
            line: sketchId,
            index: index + 1,
            at: at,
            insert: true,
          ),
        ),
        _ => null,
      };

  /// Le point suit le doigt ; un bout colle à ce qu'il survole.
  Transition dragLinePoint(DragUpdateGesture g) =>
      Transition.withSlot<LineTool>(
        lineToolSlot,
        (t) => switch (t.drag) {
          final d? => Transition.set(
            lineToolSlot,
            LineTool(drag: _follow(d, g)),
          ),
          null => null,
        },
      );

  static LineDrag _follow(LineDrag d, DragUpdateGesture g) {
    if (!d.tip) return d.to(g.world);
    return switch (g.target) {
      // Le bout d'une autre ligne : les deux se joindront au lâcher.
      HitObject(
        object: MapLineVertex(:final sketchId, :final index, tip: true),
        :final point,
      )
          when sketchId != d.line =>
        d.to(
          point,
          onto: LinePoint(line: sketchId, index: index, at: point),
        ),
      // Une autre ligne ou un autre calque, la route, un pin : le bout s'y
      // pose.
      HitObject(object: MapSketchEdge(:final sketchId), :final point)
          when sketchId != d.line =>
        d.to(point),
      HitObject(object: MapPin() || RouteElements(), :final point) => d.to(
        point,
      ),
      _ => d.to(g.world),
    };
  }

  /// Le point glissé se pose là où il colle, ou là où le doigt se lève.
  Transition dropLinePoint() => Transition.withSlot<LineTool>(
    lineToolSlot,
    (t) => switch (t.drag) {
      final d? => Transition.set(lineToolSlot, null).dispatching(
        SketchDispatch(tripId, switch (d) {
          LineDrag(:final onto?) => .joinLines(
            d.line,
            d.index,
            onto.line,
            onto.index,
          ),
          LineDrag(insert: true) => .insertLinePoint(d.line, d.index, d.at),
          _ => .moveLinePoint(d.line, d.index, d.at),
        }),
      ),
      null => null,
    },
  );
}

/// L'outil Lignes en main : poser des lignes, n'importe où, et reprendre
/// celles qui sont posées.
///
/// - Toucher la carte, ou un calque, pose le premier point d'une ligne ; le
///   toucher suivant pose le second, et la ligne est un calque.
/// - Les points de chaque ligne se glissent, départ et arrivée compris ;
///   glisser le milieu d'un segment y ajoute un point. Un bout colle à ce
///   qu'il survole, et lâché sur le bout d'une autre ligne de même mobilité,
///   les deux n'en font qu'une (voir [LineReshaping]).
/// - Toucher un point ouvre son menu, pour le supprimer.
///
/// Glisser ailleurs déplace la carte. Comme la gomme, l'outil touche aux
/// tracés gardés : ce n'est pas un `SketchToolMode`.
final class SketchLining extends TripMode with LineReshaping {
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
      object: MapLineVertex(:final sketchId, :final index),
      :final point,
    ) =>
      Transition.set(
        lineToolSlot,
        LineTool(
          menu: LinePoint(line: sketchId, index: index, at: point),
        ),
      ),
    HitObject(object: MapLineMidpoint()) => Transition.stay(),
    // Sur un calque, la route ou un pin, le point s'y pose.
    HitObject(
      object: MapSketchEdge() || MapSketchTip() || MapPin() || RouteElements(),
      :final point,
    ) =>
      _pose(point),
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
      ).dispatching(SketchDispatch(tripId, .startLine(id, start, point)));
    }
    return Transition.set(
      lineToolSlot,
      tool?.menu != null ? null : LineTool(start: point),
    );
  });

  /// Saisir un point abandonne un premier point posé et un menu ouvert.
  @override
  Transition onDragStart(DragStartGesture g) =>
      switch (LineReshaping.grabbed(g.sourceObject, g.world)) {
        final tool? => Transition.set(lineToolSlot, tool),
        null => Transition.stay(),
      };

  @override
  Transition onDragging(DragUpdateGesture g) => dragLinePoint(g);

  @override
  Transition onDragEnd(DragEndGesture g) => dropLinePoint();

  @override
  Transition onDragCancel(DragCancelGesture g) =>
      Transition.set(lineToolSlot, null);

  /// Supprime le point [point] de sa ligne. Avec moins de deux points, la
  /// ligne disparaît.
  Transition removePoint(LinePoint point) =>
      Transition.set(lineToolSlot, null).dispatching(
        SketchDispatch(tripId, .removeLinePoint(point.line, point.index)),
      );
}
