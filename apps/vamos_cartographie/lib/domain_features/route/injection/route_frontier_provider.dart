import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';

part 'route_frontier_provider.g.dart';

/// La route et le tracé qui la prolonge, mis bout à bout.
///
/// Une seule polyligne, donc une seule position pour dire jusqu'où la route
/// va : avant [routeEnd] c'est de la route, après c'est du tracé. C'est ce qui
/// permet au marqueur d'arrivée d'être une poignée plutôt qu'un point fixe.
final class RouteFrontier {
  const RouteFrontier({
    required this.line,
    required this.routeEnd,
    required this.planId,
    required this.edgeId,
  });

  /// Route puis tracé, sans doubler le point qu'ils partagent.
  final RoutePolyline line;

  /// Position de l'arrivée actuelle sur [line].
  final double routeEnd;

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

}

/// La frontière du voyage, si un tracé gardé part bien de l'arrivée.
///
/// Null sinon : sans tracé à absorber, le marqueur d'arrivée reste ce qu'il
/// était — la poignée d'une sélection de portion.
///
/// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
/// fourche n'est pas dessinable, il n'y en a jamais deux.
@Riverpod(keepAlive: true)
RouteFrontier? routeFrontier(Ref ref, TripId tripId, MapCameraReader camera) {
  final route = ref.watch(
    routeStoreProvider(tripId).select((s) => s.route?.current),
  );
  if (route == null || route.geometry.length < 2) return null;

  // Pas encore lu, ou illisible : pas de frontière, la route seule.
  final plans = ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return null;

  for (final plan in plans) {
    for (final edge in plan.edges) {
      if (plan.node(edge.from).anchor is! EndRouteAnchor) continue;
      final sketch = plan.lineOf(edge, onRoute: (a) => routePointOf(a, route));
      if (sketch.length < 2) continue;
      return RouteFrontier(
        line: RoutePolyline([
          for (final p in route.geometry) camera.latLngToWorldOffset(p),
          // Le premier point du tracé est l'arrivée de la route : la ligne
          // continue, elle ne le compte pas deux fois.
          for (final p in sketch.skip(1)) camera.latLngToWorldOffset(p),
        ]),
        routeEnd: route.geometry.length - 1.0,
        planId: plan.id,
        edgeId: edge.id,
      );
    }
  }
  return null;
}
