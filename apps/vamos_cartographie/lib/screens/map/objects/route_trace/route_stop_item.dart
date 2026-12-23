import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/route_trace_item.dart';

/// Un arrêt de la ligne affichée (arrêt de bus, gare, port) : un point blanc
/// cerclé de la couleur du tracé.
final class RouteStopItem extends PointItem {
  RouteStopItem({
    required this.object,
    required this.worldPosition,
    required this.color,
  });

  /// La ligne : ses arrêts non plus ne se touchent pas.
  @override
  final MapRouteTrace object;

  @override
  final WorldOffset worldPosition;

  final Color color;

  @override
  ScreenLength get visualRadius => 5.px;

  @override
  ScreenLength get hitRadius => visualRadius;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawGroup([
    DrawCircle(center: worldPosition, radius: visualRadius, style: Fill(color)),
    DrawCircle(
      center: worldPosition,
      radius: 3.px,
      style: const Fill(Color(0xFFFFFFFF)),
    ),
  ]);
}
