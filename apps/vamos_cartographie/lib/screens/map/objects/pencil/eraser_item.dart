import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// La gomme sous le doigt, pendant qu'elle frotte : un disque de sa taille,
/// pour voir ce qu'elle va emporter.
final class EraserItem extends PointItem {
  EraserItem({required this.worldPosition});

  @override
  final MapEraser object = const MapEraser();

  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => SketchErasing.radiusPx.px;

  /// Le doigt est déjà sur elle : elle ne se touche pas.
  @override
  bool get isHitTestable => false;

  @override
  ScreenLength get hitRadius => 0.px;

  @override
  int get zIndex => ZIndex.handle;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: const Fill(Color(0x55FFFFFF)),
    ),
    DrawCircle(
      center: worldPosition,
      radius: visualRadius,
      style: Stroke(const Color(0xFFE57373), width: 2.px),
    ),
  ]);
}
