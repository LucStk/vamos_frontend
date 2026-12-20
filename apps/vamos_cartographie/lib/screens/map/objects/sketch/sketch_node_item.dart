import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// Un nœud d'un tracé gardé : un petit rond clair cerclé du gris du tracé.
final class SketchNodeItem extends PointItem {
  SketchNodeItem({required this.object, required this.worldPosition});

  @override
  final MapSketchNode object;

  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => 4.px;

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
      style: Stroke(const Color(0xFF6E6E6E), width: 1.5.px),
    ),
  ]);
}
