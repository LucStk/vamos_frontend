import 'dart:math' as math;
import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/sketch_magnet.dart';

/// Un trait que l'aimant recale : une lueur blanche qui pulse sur lui.
/// Animations réduites, elle reste fixe. Rien à toucher dessus.
final class MagnetItem extends LineItem {
  MagnetItem(List<WorldOffset> line)
    : worldSegments = projectLine<WorldOffset>(line, (w) => w);

  @override
  final MapSketchSegment object = const MapSketchSegment();

  @override
  final List<WorldSegment> worldSegments;

  @override
  bool get isHitTestable => false;

  @override
  ScreenLength get visualRadius => 6.px;

  @override
  ScreenLength get hitRadius => 0.px;

  static const _period = 1.0; // secondes

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    final pulse = context.time == 0
        ? 0.6
        : 0.5 - 0.5 * math.cos(2 * math.pi * context.time / _period);
    return DrawPath(
      path: path,
      style: Stroke(
        Color.fromRGBO(255, 255, 255, 0.15 + 0.65 * pulse),
        width: visualRadius,
        cap: StrokeCap.round,
        join: StrokeJoin.round,
      ),
    );
  }
}

List<MagnetItem> magnetItems(Ref ref, TripId tripId) => [
  for (final MagnetJob(:stroke) in ref.watch(
    sketchMagnetProvider(tripId).select((m) => m.working),
  ))
    MagnetItem([stroke.from, ...stroke.points]),
];
