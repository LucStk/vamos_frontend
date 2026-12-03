import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/route.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';

/// Où se trouve un nœud ancré à la route, maintenant.
///
/// Une ancre d'extrémité ne garde pas de position : le départ et l'arrivée
/// sont là où la route est au moment où l'on lit le plan. Une ancre de section
/// garde la sienne, donc le plan reste au bon endroit même si la route a
/// changé — et c'est le serveur qui refusera la section disparue à la
/// validation (`INVALID_ANCHOR`).
LatLng routePointOf(RouteAnchor anchor, RouteFields route) => switch (anchor) {
  StartRouteAnchor() => route.startPoint,
  // Une route sans point : son arrivée est son origine.
  EndRouteAnchor() =>
    route.geometry.isEmpty ? route.startPoint : route.geometry.last,
  SectionAnchor(:final position) => position,
};
