import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/style/trip_style.dart';

final class RouteTraceItem extends LineItem {
  RouteTraceItem({
    required this.object,
    required this.worldSegments,
    required this.color,
  });

  @override
  final MapRouteTrace object;

  @override
  final List<WorldSegment> worldSegments;

  final Color color;

  /// Un peu plus large que les voyages.
  @override
  ScreenLength get visualRadius => 3.px;

  /// À la portée d'un doigt.
  @override
  ScreenLength get hitRadius => 12.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => TripStyle.build(
    path,
    TripStyle.resolver.resolve(context),
    radius: visualRadius,
    color: color,
  );
}
