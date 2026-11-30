import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/map/camera/camera_vision.dart';
import 'package:vamos_cartographie/map/camera/flutter_map_camera.dart';
part 'map_camera_provider.g.dart';

/// France métropolitaine : du sud-ouest au nord-est.
const _franceBounds = CameraVision(
  bounds: MapLatLngBounds(
    southWest: LatLng(41.3, -5.2),
    northEast: LatLng(51.1, 9.6),
  ),
);

@Riverpod(
  keepAlive: true,
) // plus de dependencies: [] : le provider n'est plus scopé
FlutterMapCamera mapCamera(Ref ref) {
  final camera = FlutterMapCamera(
    MapController(),
    initialVision: _franceBounds,
  );
  ref.onDispose(camera.dispose);
  return camera;
}

/// La caméra une fois la carte montée, sinon `null`.
/// Pont entre `camera.ready` (ValueNotifier) et Riverpod.
@Riverpod(keepAlive: true)
FlutterMapCamera? readyCamera(Ref ref) {
  final camera = ref.watch(mapCameraProvider);

  void onChange() => ref.invalidateSelf();
  camera.ready.addListener(onChange);
  ref.onDispose(() => camera.ready.removeListener(onChange));

  return camera.ready.value ? camera : null;
}
