import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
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
}
