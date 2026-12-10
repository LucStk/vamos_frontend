import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// La ligne que l'outil Lignes tire : un trait droit d'un point à l'autre,
/// et un rond sur chaque jointure.
List<SceneItem> lineDraftItems(LineDraft? draft) {
  if (draft == null) return const [];
  final points = [draft.from, ...draft.joints];
  return [
    if (points.length > 1)
      _LineDraftItem(
        worldSegments: [
          for (var i = 0; i + 1 < points.length; i++)
            (points[i], points[i + 1]),
        ],
      ),
    for (final p in points) _JointItem(worldPosition: p),
  ];
}

const _color = Color(0xFF424242);

final class _LineDraftItem extends LineItem {
  _LineDraftItem({required this.worldSegments});

  @override
  final List<WorldSegment> worldSegments;

  @override
  MapObject get object => const MapLineDraft();

  @override
  ScreenLength get visualRadius => 2.px;

  @override
  ScreenLength get hitRadius => 0.px;

  @override
  int get zIndex => ZIndex.marker;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawPath(
    path: path,
    style: Stroke(_color, width: 2.5.px),
  );
}

final class _JointItem extends PointItem {
  _JointItem({required this.worldPosition});

  @override
  MapObject get object => const MapLineDraft();

  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => 5.px;

  @override
  ScreenLength get hitRadius => 0.px;

  @override
  int get zIndex => ZIndex.marker;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: const Fill(Color(0xFFFFFFFF)),
    ),
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: Stroke(_color, width: 2.px),
    ),
  ]);
}
