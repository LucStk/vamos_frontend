import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/map/camera/camera_vision.dart';
import 'package:vamos_cartographie/map/camera/flutter_map_camera.dart';

part 'atlas_camera_provider.g.dart';

/// Le monde entier, le temps que la première planche arrive.
const _world = CameraVision(
  bounds: MapLatLngBounds(south: -58, west: -170, north: 78, east: 179),
);

/// La caméra de la planche, distincte de celle de l'Explorer.
///
/// Les deux vues sont des écrans frères qui ne partagent pas leur point de
/// vue : revenir à l'Explorer doit le retrouver là où on l'a laissé, et la
/// planche se recadre sur son territoire à chaque changement de cadre. Une
/// seule caméra pour les deux, et chaque bascule détruirait la vue de l'autre.
///
/// `keepAlive` pour la raison symétrique : rouvrir l'Atlas doit le retrouver
/// où on l'a laissé, comme la route `/atlas` qui se pose par-dessus la carte
/// sans rien reconstruire.
@Riverpod(keepAlive: true)
FlutterMapCamera atlasCamera(Ref ref) {
  final camera = FlutterMapCamera(MapController(), initialVision: _world);
  ref.onDispose(camera.dispose);
  return camera;
}
