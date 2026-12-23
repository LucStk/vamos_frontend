import 'dart:ui';

import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/route_trace_item.dart';

part 'route_trace_item_provider.g.dart';

/// Les couleurs des réseaux mis en avant par les styles de la carte
/// (`walk-hiking-route` et `bike-cycle-route`).
const _hiking = Color(0xFFD9534F);
const _bicycle = Color(0xFF00897B);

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
    color: route.category == 'route:bicycle' ? _bicycle : _hiking,
  );
}
