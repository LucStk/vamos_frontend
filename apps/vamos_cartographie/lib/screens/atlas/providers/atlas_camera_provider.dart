import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_vision.dart';
import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';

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
/// La dernière pose de la planche, retenue entre deux visites.
///
/// D'un onglet à l'autre, la planche reste montée. Mais quand une autre page
/// remplace les onglets (le profil après une connexion), la caméra survit et
/// pas le `FlutterMap` : au retour, un nouveau se monte et repart de
/// `MapOptions`, donc du monde.
/// `initialCameraFit` est figé à la création de la caméra et ne peut pas
/// servir à ça.
///
/// Un porteur mutable plutôt qu'un `Notifier` : la pose change à chaque image
/// d'un panoramique et personne n'a à être réveillé pour ça. Elle n'est lue
/// qu'au montage de la carte.
final class AtlasLastPose {
  CameraPose? value;
}

@Riverpod(keepAlive: true)
AtlasLastPose atlasLastPose(Ref ref) => AtlasLastPose();

@Riverpod(keepAlive: true)
FlutterMapCamera atlasCamera(Ref ref) {
  final camera = FlutterMapCamera(MapController(), initialVision: _world);
  ref.onDispose(camera.dispose);
  return camera;
}
