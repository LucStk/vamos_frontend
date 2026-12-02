import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/objects/sketch_trace/sketch_segment_item.dart';

/// Les plans gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout où ils ne sont pas en cours d'édition — en lecture du
/// voyage et en édition sans outil. Dans l'outil « Tracer », c'est le tracé du
/// slot qui est dessiné : la version vivante, pas celle du disque.
///
/// Rien à toucher dessus pour l'instant : les rendre manipulables demandera de
/// décider ce que valent les gestes dessus.
List<SketchSegmentItem> storedPlanItems(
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
        SketchSegmentItem(
          object: const MapSketchSegment(),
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
