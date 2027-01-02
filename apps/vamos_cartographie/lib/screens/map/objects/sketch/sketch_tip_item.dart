import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// Le bout libre d'une arête gardée : il se saisit de loin. Le crayon en main,
/// une poignée à la couleur de sa mobilité le montre ([color]) ; sinon rien
/// n'est dessiné. Plus large que l'arête, il passe devant elle : glisser près du
/// bout prolonge le tracé plutôt que d'y greffer une branche.
final class SketchTipItem extends PointItem {
  SketchTipItem({
    required this.object,
    required this.worldPosition,
    this.color,
  });

  /// Null : pas de poignée à l'écran.
  final Color? color;

  @override
  final MapSketchTip object;

  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => color == null ? 0.px : 6.px;

  @override
  ScreenLength get hitRadius => 28.px;

  @override
  int get zIndex => ZIndex.handle;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    if (color case final color?) ...[
      DrawCircle(
        center: worldPosition,
        radius: visualRadius,
        style: const Fill(Color(0xFFFFFFFF)),
      ),
      DrawCircle(
        center: worldPosition,
        radius: visualRadius,
        style: Stroke(color, width: 3.px),
      ),
    ],
  ]);
}
