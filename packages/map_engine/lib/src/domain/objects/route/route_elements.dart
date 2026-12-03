import 'package:map_engine/src/domain/camera/map_camera.dart';
import 'package:map_engine/src/domain/map_hit.dart';
import 'package:map_engine/src/domain/objects/objects.dart';
import 'package:trip_application/trip_application.dart';

abstract class RouteElements extends MapObject {
  @override
  bool get isDraggable => true;
  @override
  bool get isMovedByDrag => false;
}

extension HitObjectRouteElementstoAnchor on HitObject<RouteElements> {
  /// L'ancre telle qu'une session d'édition la retient : ce que le hit
  /// désigne, et où il est.
  ///
  /// Sans caméra : la position géographique d'une section n'est calculée qu'à
  /// l'écriture, pour que la mémoire d'une session ne dépende pas du zoom.
  RouteSketchAnchor toSketchAnchor() => RouteSketchAnchor(
    spot: switch (object) {
      MapMobilitySpan t => RouteSectionSpot(t.id),
      MapTripEnd _ => const RouteEndSpot(),
      MapTripStart() => const RouteStartSpot(),
      _ => throw UnimplementedError(
        'Unsupported route element: ${object.runtimeType}',
      ),
    },
    point: point,
  );

  RouteAnchor toRouteAnchor(MapCameraReader camera) => switch (object) {
    MapMobilitySpan t => SectionAnchor(
      position: camera.worldOffsetToLatLng(point),
      sectionId: t.id,
    ),
    MapTripEnd _ => EndRouteAnchor(),
    MapTripStart() => StartRouteAnchor(),
    _ => throw UnimplementedError(
      'Unsupported route element: ${object.runtimeType}',
    ),
  };
}

/// Ce qu'une ancre de tracé dit au serveur.
extension SketchAnchorOnRoute on SketchAnchor {
  /// L'ancre telle que le serveur la comprend, null s'il n'en sait rien.
  ///
  /// C'est ici que la caméra sert : une section est désignée par son id, et sa
  /// position géographique se calcule au moment où on l'envoie.
  RouteAnchor? toRouteAnchor(MapCameraReader camera) => switch (this) {
    RouteSketchAnchor(:final spot) => switch (spot) {
      RouteStartSpot() => const StartRouteAnchor(),
      RouteEndSpot() => const EndRouteAnchor(),
      RouteSectionSpot(:final sectionId) => SectionAnchor(
        sectionId: sectionId,
        position: camera.worldOffsetToLatLng(point),
      ),
    },
    // Le serveur ne connaît pas les plans : une branche ne se valide pas
    // seule, il faut d'abord que ce dont elle part devienne de la route.
    PlanSketchAnchor() => null,
  };
}
