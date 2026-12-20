import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';

/// Entrer dans l'outil « Tracer » depuis [anchor] : un calque neuf, qui part
/// de là.
Transition drawFrom(
  WidgetRef ref,
  TripId tripId,
  HitObject<RouteElements> anchor, {
  required bool originOnly,
}) => SketchEdition.startFromCursor(tripId, anchor, originOnly: originOnly);

/// D'où part un tracé jusqu'au curseur : l'arrivée de la route, ou l'origine
/// tant qu'elle n'a aucun point. Null si le voyage n'a pas de route chargée.
HitObject<RouteElements>? traceStart(WidgetRef ref, TripId tripId) {
  final route = ref.read(routeStoreProvider(tripId)).route?.current;
  if (route == null) return null;
  final camera = ref.read(mapCameraProvider);
  return route.geometry.isEmpty
      ? HitObject<RouteElements>(
          object: MapTripStart(tripId),
          point: camera.latLngToWorldOffset(route.startPoint),
        )
      : HitObject<RouteElements>(
          object: MapTripEnd(tripId),
          point: camera.latLngToWorldOffset(route.geometry.last),
        );
}
