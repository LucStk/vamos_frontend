import 'package:domain_core/domain_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';

class _Camera extends Fake implements MapCameraController {
  final fits = <MapEdgeInsets>[];

  @override
  CameraPose get pose =>
      const CameraPose(center: LatLng(0, 0), zoom: 5, rotationDeg: 0);

  @override
  void fitBounds(
    MapLatLngBounds bounds, {
    MapEdgeInsets padding = MapEdgeInsets.zero,
    double? maxZoom,
  }) => fits.add(padding);

  @override
  void panTo(LatLng center) {}
}

const _bounds = MapLatLngBounds(north: 2, south: 1, east: 2, west: 1);
const _covered = MapEdgeInsets.only(top: 180, bottom: 90);

void main() {
  late _Camera camera;
  late CameraDirector director;

  setUp(() {
    camera = _Camera();
    director = CameraDirector(camera: camera);
  });

  Future<void> submit(CameraTarget target) async {
    director.submit(CameraRequest(target, priority: CameraPriority.explicit));
    await pumpEventQueue();
  }

  test('le cadrage d’un voyage est refait une fois la barre mesurée', () async {
    await submit(const FitBounds(_bounds));
    director.updateFitPadding(_covered);
    expect(camera.fits, hasLength(2));
    expect(camera.fits.last, same(_covered));
  });

  test('la vue bougée depuis n’est pas reprise à l’utilisateur', () async {
    await submit(const FitBounds(_bounds));
    director.onUserGesture();
    director.updateFitPadding(_covered);
    expect(camera.fits, hasLength(1));

    await submit(const FitBounds(_bounds));
    await submit(const PanTo(LatLng(0, 0)));
    director.updateFitPadding(_covered);
    expect(camera.fits, hasLength(2));
  });
}
