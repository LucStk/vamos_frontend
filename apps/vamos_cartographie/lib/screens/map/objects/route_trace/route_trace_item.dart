import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/style/trip_style.dart';

/// Le tracé d'un GR, d'une véloroute ou d'une ligne de transport, à regarder seulement : le doigt passe
/// au travers.
final class MapRouteTrace extends MapObject {
  const MapRouteTrace(this.id);

  final String id;

  @override
  bool get isHitTestable => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapRouteTrace && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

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

  @override
  ScreenLength get hitRadius => visualRadius;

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
