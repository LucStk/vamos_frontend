import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

/// Le pont entre les latitudes du disque et les offsets de la scène.
///
/// Un tracé en cours est en coordonnées monde — c'est là que les gestes le
/// posent — et il se garde en latitudes. La conversion demande la caméra, que
/// l'éditeur n'a pas, et qu'il n'a pas à avoir. L'application la lui prête
/// ici, et les tests une version de papier.
abstract interface class SketchProjector {
  LatLng toLatLng(WorldOffset point);

  WorldOffset toWorld(LatLng point);
}
