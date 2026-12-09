import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';

/// Entrer dans l'outil « Tracer » depuis [anchor].
///
/// Dessiner depuis l'arrivée reprend le plan qui en part, quand il y en a un :
/// c'est le prolonger, pas en commencer un autre à côté. Sans ça le tracé
/// gardé n'apparaîtrait même pas dans l'outil, qui ne dessine que le tracé
/// vivant.
Transition drawFrom(
  WidgetRef ref,
  TripId tripId,
  HitObject<RouteElements> anchor, {
  required bool originOnly,
}) {
  if (anchor.object is MapTripEnd) {
    final at = ref
        .read(routeFrontierProvider(tripId, ref.read(mapCameraProvider)))
        ?.sketch;
    if (at != null) {
      return SketchEdition.resume(
        MapPlanEdge(tripId: tripId, planId: at.planId, edgeId: at.edgeId),
      );
    }
  }
  return SketchEdition.startFromCursor(tripId, anchor, originOnly: originOnly);
}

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
