import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';

/// Ce que l'outil Lignes montre : le premier point posé seul, puis les
/// points de la ligne en cours, à glisser, et le milieu de chaque segment,
/// d'où l'on tire un point de plus. Le point glissé se voit sous le doigt.
List<SceneItem> lineToolItems(Ref ref, TripId tripId, MapCameraReader camera) {
  final tool = ref.watch(modeSlotProvider(lineToolSlot));
  if (tool == null) return const [];
  if (tool.start case final start?) {
    return [_PointItem(object: const MapLineDraft(), worldPosition: start)];
  }
  final id = tool.line;
  final plan = ref
      .watch(storedSketchesProvider(tripId))
      .value
      ?.where((p) => p.id == id)
      .firstOrNull;
  if (id == null || plan == null) return const [];

  final points = [for (final p in plan.line) camera.latLngToWorldOffset(p)];
  final drag = tool.drag;
  // La ligne telle qu'elle sera au lever du doigt.
  final shown = switch (drag) {
    null => points,
    LineDrag(insert: true, :final index, :final at)
        when index <= points.length =>
      [...points]..insert(index, at),
    LineDrag(:final index, :final at) when index < points.length => [
      ...points,
    ]..[index] = at,
    _ => points,
  };
  return [
    for (var i = 0; i < points.length; i++)
      _PointItem(
        object: MapLineVertex(planId: id, index: i, count: points.length),
        worldPosition: points[i],
      ),
    if (drag == null)
      for (var i = 0; i + 1 < points.length; i++)
        _PointItem(
          object: MapLineMidpoint(planId: id, index: i),
          worldPosition: WorldOffset(
            (points[i].value + points[i + 1].value) / 2,
          ),
          mid: true,
        ),
    if (drag != null) ...[
      _LineItem(
        worldSegments: [
          for (var i = 0; i + 1 < shown.length; i++) (shown[i], shown[i + 1]),
        ],
      ),
      _PointItem(object: const MapLineDraft(), worldPosition: drag.at),
    ],
  ];
}

const _color = Color(0xFF424242);

final class _LineItem extends LineItem {
  _LineItem({required this.worldSegments});

  @override
  final List<WorldSegment> worldSegments;

  @override
  MapObject get object => const MapLineDraft();

  @override
  ScreenLength get visualRadius => 2.px;

  @override
  ScreenLength get hitRadius => 0.px;

  @override
  int get zIndex => ZIndex.handle;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawPath(
    path: path,
    style: Stroke(_color, width: 2.5.px),
  );
}

/// Un point de la ligne, plein, ou le milieu d'un segment ([mid]), plus
/// petit et pâle. Large sous le doigt.
final class _PointItem extends PointItem {
  _PointItem({
    required this.object,
    required this.worldPosition,
    this.mid = false,
  });

  @override
  final MapObject object;

  @override
  final WorldOffset worldPosition;

  final bool mid;

  @override
  ScreenLength get visualRadius => mid ? 4.px : 6.px;

  @override
  ScreenLength get hitRadius => mid ? 14.px : 20.px;

  @override
  int get zIndex => ZIndex.handle;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: Fill(mid ? const Color(0xB3FFFFFF) : const Color(0xFFFFFFFF)),
    ),
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: Stroke(mid ? _color.withValues(alpha: 0.6) : _color, width: 2.px),
    ),
  ]);
}
