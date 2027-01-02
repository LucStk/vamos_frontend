import 'package:dartz/dartz.dart' show Either, Right;
import 'package:domain_core/domain_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/poi_near.dart';

/// Un degré vaut cent pixels, à l'écran comme dans le monde.
class _Camera extends Fake implements MapCameraController {
  @override
  WorldOffset latLngToWorldOffset(LatLng p) =>
      WorldOffset(Offset(p.longitude * 100, p.latitude * 100));
  @override
  LatLng worldOffsetToLatLng(WorldOffset o) =>
      LatLng(o.value.dy / 100, o.value.dx / 100);
  @override
  ScreenOffset worldToScreen(WorldOffset o) => ScreenOffset(o.value);
  @override
  ScreenOffset latLngToScreenOffset(LatLng p) =>
      ScreenOffset(latLngToWorldOffset(p).value);
}

class _Pins extends Fake implements PinEditor {
  LatLng dropped = const LatLng(0, 0);
  PinPlace server = (position: const LatLng(0, 0), poi: null);
  final placed = <PinPlace>[];

  @override
  LatLng? currentPosition(PinId id) => dropped;
  @override
  PinPlace? serverPlace(PinId id) => server;
  @override
  Future<Either<Failure, PinRemoteModel>> createPin(
    PinPlace place, {
    String title = '',
  }) => movePin(PinId('p'), place);
  @override
  Future<Either<Failure, PinRemoteModel>> movePin(
    PinId id,
    PinPlace place,
  ) async {
    placed.add(place);
    return Right(
      PinRemoteModel(id: id, position: place.position, poi: place.poi),
    );
  }
}

class _History extends Fake implements TripHistory {
  final steps = <EditStep>[];
  @override
  void recordAfter(EditStep step) => steps.add(step);
}

class _Scope extends Fake implements AppCommandScope, TripScope {
  _Scope(this.points);

  final List<PointOfInterest> points;
  @override
  final _Camera camera = _Camera();
  @override
  final _Pins pinEditor = _Pins();
  @override
  final _History history = _History();
  @override
  TripScope forTrip(TripId tripId) => this;
  @override
  PinPlace? poiNear(WorldOffset position, {required double within}) =>
      _near(points, camera, position, within: within);
}

const _near = poiNear;

void main() {
  const camping = PointOfInterest(
    id: 'way/42',
    category: PoiCategory.camping,
    position: LatLng(1, 1),
    name: 'Camping du Lac',
  );
  const water = PointOfInterest(
    id: 'node/7',
    category: PoiCategory.eau,
    position: LatLng(1, 1.1),
  );
  const onCamping = (
    position: LatLng(1, 1),
    poi: (id: 'way/42', category: 'camping', name: 'Camping du Lac'),
  );
  final trip = TripId('t');
  final pin = PinId('p');
  late _Scope scope;
  setUp(() => scope = _Scope(const [camping, water]));

  Future<PinPlace> create(double x, double y) async {
    await CreatePin(
      tripId: trip,
      position: WorldOffset(Offset(x, y)),
    ).handle(scope);
    return scope.pinEditor.placed.single;
  }

  Future<PinPlace> drop(LatLng at) async {
    scope.pinEditor.dropped = at;
    await CommitPinMove(tripId: trip, pinId: pin).handle(scope);
    return scope.pinEditor.placed.single;
  }

  test('un pin créé sur un camping lui est lié', () async {
    expect(await create(100, 100), onCamping);
  });

  test("un pin créé à côté d'un camping reste libre, où on l'a mis", () async {
    expect(await create(95, 100), (position: const LatLng(1, .95), poi: null));
  });

  test("un pin lâché près d'une aménité se pose sur la plus proche", () async {
    expect(await drop(const LatLng(1, 1.04)), onCamping);
    final step = scope.history.steps.single as PinMoveStep;
    expect(step.from, (position: const LatLng(0, 0), poi: null));
    expect(step.to, onCamping);
  });

  test("un pin glissé loin de son camping s'en détache", () async {
    scope.pinEditor.server = onCamping;
    expect((await drop(const LatLng(3, 3))).poi, isNull);
    expect((scope.history.steps.single as PinMoveStep).from, onCamping);
  });
}
