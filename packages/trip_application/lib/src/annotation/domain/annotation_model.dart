import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';

/// Type d'annotation de terrain.
enum AnnotationType {
  undocumentedPath,
  impassable,
  hazard,
  scenic,
}

/// Géométrie d'une annotation : un point ou une ligne.
sealed class AnnotationGeometry {
  const AnnotationGeometry();
}

final class PointAnnotation extends AnnotationGeometry {
  const PointAnnotation(this.position);
  final LatLng position;
}

final class LineAnnotation extends AnnotationGeometry {
  const LineAnnotation(this.points);
  final List<LatLng> points;
}

/// Annotation de terrain posée sur la carte.
final class MapAnnotation implements HasId {
  const MapAnnotation({
    required this.id,
    required this.annotationType,
    required this.geometry,
    required this.creatorId,
    this.tripId,
    this.description = '',
  });

  @override
  final MapAnnotationId id;
  final AnnotationType annotationType;
  final AnnotationGeometry geometry;
  final String description;
  final Id<dynamic> creatorId;
  final TripId? tripId;
}

typedef MapAnnotationId = Id<MapAnnotation>;
