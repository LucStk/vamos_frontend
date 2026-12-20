import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:trip_application/src/route/domain/route.dart';

/// L'emprise du voyage : sa route (départ compris) et tous ses tracés, même
/// ceux qui ne rejoignent pas la route.
///
/// Les bornes que le serveur donne à la route ne voient pas les tracés :
/// celles-ci les englobent. Null quand il n'y a aucun point.
MapLatLngBounds? tripExtent(
  RouteFields? route,
  Iterable<StoredSketch> sketches,
) {
  final points = <LatLng>[
    if (route != null) ...[route.startPoint, ...route.geometry],
    for (final sketch in sketches) ...[
      for (final node in sketch.nodes) node.point,
      for (final edge in sketch.edges) ...edge.points,
    ],
  ];
  if (points.isEmpty) return null;
  return MapLatLngBounds.fromPoints(points);
}
