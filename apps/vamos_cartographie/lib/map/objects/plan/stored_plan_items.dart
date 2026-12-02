import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_item.dart';

/// Les plans gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout où ils ne sont pas en cours d'édition — en lecture du
/// voyage et en édition sans outil. Dans l'outil « Tracer », c'est le tracé du
/// slot qui est dessiné : la version vivante, pas celle du disque.
///
/// Chaque arête se désigne d'un toucher : `TripEditMode` la sélectionne, et le
/// dock propose d'en faire quelque chose.
List<StoredPlanItem> storedPlanItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera,
) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];

  // Pas encore lu, ou illisible : la carte montre la route seule.
  final plans = ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return const [];

  return [
    for (final plan in plans)
      for (final edge in plan.edges)
        StoredPlanItem(
          object: MapPlanEdge(
            tripId: tripId,
            planId: plan.id,
            edgeId: edge.id,
          ),
          worldSegments: projectLine(
            plan.lineOf(edge, onRoute: (a) => _routePoint(a, route)),
            camera.latLngToWorldOffset,
          ),
        ),
  ];
}

/// Où se trouve un nœud ancré à la route, maintenant.
LatLng _routePoint(RouteAnchor anchor, RouteFields route) => switch (anchor) {
  StartRouteAnchor() => route.startPoint,
  // Une route sans point : son arrivée est son origine.
  EndRouteAnchor() =>
    route.geometry.isEmpty ? route.startPoint : route.geometry.last,
  SectionAnchor(:final position) => position,
};
