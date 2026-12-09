import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/map/objects/shared/pin/push_pin_style.dart';

/// Un pin du voyage : une punaise rouge plantée librement sur la carte, non
/// liée à la route. Elle se déplace au doigt.
final class PinItem extends PointItem {
  PinItem({required this.object, required this.worldPosition});

  @override
  final MapPin object;
  @override
  final WorldOffset worldPosition;

  static const _color = Color(
    0xFFE53935,
  ); // rouge vif, distinctif des waypoints

  @override
  ScreenLength get visualRadius => 9.px;

  @override
  ScreenLength get hitRadius => 20.px;

  @override
  int get zIndex => ZIndex.marker;

  @override
  bool isHitAt(WorldOffset p, double zoomScale) => PushPinStyle.isHitAt(
    p,
    tip: worldPosition,
    zoomScale: zoomScale,
    padPx: hitRadius.value / 2,
  );

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => PushPinStyle.build(anchor: worldPosition, color: _color);
}
