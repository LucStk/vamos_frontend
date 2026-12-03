import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';

/// Le pont entre les latitudes du disque et les offsets de la scène.
///
/// Un tracé en cours est en coordonnées monde — c'est là que les gestes le
/// posent — et il se garde en latitudes. La conversion demande la caméra, et
/// résoudre une ancre de section demande la route : deux choses que l'éditeur
/// n'a pas, et qu'il n'a pas à avoir. L'application les lui prête ici, et les
/// tests une version de papier.
abstract interface class SketchProjector {
  LatLng toLatLng(WorldOffset point);

  WorldOffset toWorld(LatLng point);

  /// L'ancre de route que désigne [anchor]. Null pour une ancre de plan : une
  /// branche part d'un tracé, pas de la route.
  RouteAnchor? toRouteAnchor(SketchAnchor anchor);
}
