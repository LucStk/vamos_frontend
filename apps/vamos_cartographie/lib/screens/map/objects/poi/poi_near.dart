import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';

/// Celui de [points] le plus proche de [position], à moins de [within] pixels
/// à l'écran, tel qu'un pin s'y pose. Null s'il n'y en a pas.
PinPlace? poiNear(
  Iterable<PointOfInterest> points,
  MapCameraReader camera,
  WorldOffset position, {
  required double within,
}) {
  final at = camera.worldToScreen(position).value;
  PointOfInterest? nearest;
  var best = within;
  for (final poi in points) {
    final distance =
        (camera.latLngToScreenOffset(poi.position).value - at).distance;
    if (distance > best) continue;
    nearest = poi;
    best = distance;
  }
  if (nearest == null) return null;
  return (
    position: nearest.position,
    poi: (id: nearest.id, category: nearest.category.key, name: nearest.name),
  );
}
