import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/map/objects/shared/pin/pin_shape.dart';
import 'package:vamos_cartographie/map/objects/shared/pin/pin_style.dart';

/// Une épingle flottante : une goutte colorée posée librement sur la carte,
/// non liée à la route.
final class PinItem extends PointItem {
  PinItem({required this.object, required this.worldPosition});

  @override
  final MapPin object;
  @override
  final WorldOffset worldPosition;

  static const _color = Color(0xFFE53935); // rouge vif, distinctif des waypoints
  static const _radius = PinStyle.defaultRadius;

  @override
  ScreenLength get visualRadius => _radius.px;

  @override
  ScreenLength get hitRadius => 20.px;

  @override
  int get zIndex => ZIndex.marker;

  @override
  bool isHitAt(WorldOffset p, double zoomScale) => PinShape.isHitAt(
    p,
    tip: worldPosition.value,
    headOffset: PinShape.head(_radius),
    zoomScale: zoomScale,
    hitRadius: hitRadius.toWorld(zoomScale),
  );

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => PinStyle.build(
    anchor: worldPosition,
    color: _color,
    radius: _radius,
  );
}
