import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';

part 'route_frontier_provider.g.dart';

/// L'arête de plan que la route prolonge.
typedef FrontierEdge = ({Id<StoredSketch> planId, Id<StoredEdge> edgeId});

/// La route et le tracé qui la prolonge, mis bout à bout.
///
/// Une seule polyligne, donc une seule position pour dire jusqu'où la route
/// va : avant [routeEnd] c'est de la route, après c'est du tracé. C'est ce qui
/// permet au marqueur d'arrivée d'être une poignée plutôt qu'un point fixe.
final class RouteFrontier {
  const RouteFrontier({
    required this.line,
    required this.routeEnd,
    this.sketch,
  });

  /// Route puis tracé, sans doubler le point qu'ils partagent. Sans tracé,
  /// c'est la route seule : la frontière ne peut alors que reculer.
  final RoutePolyline line;

  /// Position de l'arrivée actuelle sur [line].
  final double routeEnd;

  /// L'arête que la route prolonge, s'il y en a une. Null : reculer en créera
  /// une.
  final FrontierEdge? sketch;
}

/// La frontière du voyage : jusqu'où la route va, et ce qui la prolonge.
///
/// Existe dès que la route a un segment, avec ou sans tracé — reculer en crée
/// un, et c'est ainsi qu'on dé-légitime une portion d'un voyage qui n'a encore
/// rien de prévu. Le marqueur d'arrivée est donc toujours une poignée de
/// frontière, et la sélection de portion passe par la route elle-même.
///
/// Une seule arête est candidate : la première ancrée à l'arrivée. Tant qu'une
/// fourche n'est pas dessinable, il n'y en a jamais deux.
@Riverpod(keepAlive: true)
RouteFrontier? routeFrontier(Ref ref, TripId tripId, MapCameraReader camera) {
  final route = ref.watch(
    routeStoreProvider(tripId).select((s) => s.route?.current),
  );
  if (route == null || route.geometry.length < 2) return null;

  final asRoute = [
    for (final p in route.geometry) camera.latLngToWorldOffset(p),
  ];
  final routeEnd = route.geometry.length - 1.0;

  // Pas encore lu, ou illisible : la route seule, qui peut déjà reculer.
  final plans = ref.watch(storedSketchesProvider(tripId)).value ?? const [];

  for (final plan in plans) {
    for (final edge in plan.edges) {
      if (plan.node(edge.from).anchor is! EndRouteAnchor) continue;
      final sketch = plan.lineOf(edge, onRoute: (a) => routePointOf(a, route));
      if (sketch.length < 2) continue;
      return RouteFrontier(
        line: RoutePolyline([
          ...asRoute,
          // Le premier point du tracé est l'arrivée de la route : la ligne
          // continue, elle ne le compte pas deux fois.
          for (final p in sketch.skip(1)) camera.latLngToWorldOffset(p),
        ]),
        routeEnd: routeEnd,
        sketch: (planId: plan.id, edgeId: edge.id),
      );
    }
  }
  return RouteFrontier(line: RoutePolyline(asRoute), routeEnd: routeEnd);
}
