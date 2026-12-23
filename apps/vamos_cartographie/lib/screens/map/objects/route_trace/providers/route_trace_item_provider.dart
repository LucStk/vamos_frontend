import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/route_stop_item.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/route_trace_item.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/route_display.dart';

part 'route_trace_item_provider.g.dart';

/// Le tracé de l'itinéraire choisi dans la recherche, une fois reçu.
@Riverpod(keepAlive: true)
RouteTraceItem? routeTraceItem(Ref ref, MapCameraReader camera) {
  final route = ref.watch(shownRouteProvider);
  if (route == null) return null;
  final lines = ref.watch(routeTraceProvider(route.id)).value;
  if (lines == null) return null;

  return RouteTraceItem(
    object: MapRouteTrace(route.id),
    worldSegments: [
      for (final line in lines)
        ...projectLine<LatLng>(line, camera.latLngToWorldOffset),
    ],
    color: route.routeDisplay.color,
  );
}

/// Ses arrêts, si c'est une ligne de transport, une fois reçus.
@Riverpod(keepAlive: true)
List<RouteStopItem> routeStopItems(Ref ref, MapCameraReader camera) {
  final route = ref.watch(shownRouteProvider);
  if (route == null) return const [];
  final stops = ref.watch(routeStopsProvider(route.id)).value ?? const [];

  return [
    for (final stop in stops)
      RouteStopItem(
        object: MapRouteTrace(route.id),
        worldPosition: camera.latLngToWorldOffset(stop.position),
        color: route.routeDisplay.color,
      ),
  ];
}
