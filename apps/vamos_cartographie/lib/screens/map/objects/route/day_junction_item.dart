import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

/// La jonction entre deux jours : un point noir sur la route, liseré de blanc
/// pour rester lisible sur n'importe quel fond. Un repère, qu'on ne touche
/// pas.
final class DayJunctionItem extends PointItem {
  DayJunctionItem({required this.object, required this.worldPosition});

  @override
  final MapDayJunction object;
  @override
  final WorldOffset worldPosition;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);

  /// Rayon du point, liseré compris, en px écran.
  static const _radius = 6.0;

  @override
  ScreenLength get visualRadius => _radius.px;
  @override
  ScreenLength get hitRadius => 0.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawCircle(center: worldPosition, radius: _radius.px, style: Fill(_white)),
    DrawCircle(
      center: worldPosition,
      radius: (_radius - 1.5).px,
      style: Fill(_black),
    ),
  ]);
}
