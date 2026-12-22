import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart' show MapEvent;
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart' show ExploreMode;
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';

class _Camera extends Fake implements FlutterMapCamera {
  _Camera(this.zoom);

  double zoom;

  @override
  Stream<MapEvent> get events => const Stream.empty();

  @override
  CameraPose get pose =>
      CameraPose(center: const LatLng(47, 1), zoom: zoom, rotationDeg: 0);

  /// Un écran de téléphone : environ 1,1° x 1,3° au zoom 9.
  @override
  MapLatLngBounds get visibleBounds {
    final scale = 512 / (1 << zoom.toInt());
    return MapLatLngBounds(
      north: 47 + 0.65 * scale,
      south: 47 - 0.65 * scale,
      east: 1 + 0.55 * scale,
      west: 1 - 0.55 * scale,
    );
  }
}

class _Repository extends Fake implements GeosearchRepository {
  final asked = <Set<PoiCategory>>[];

  @override
  Future<PoiPage> pointsOfInterest(
    MapLatLngBounds bounds,
    Set<PoiCategory> categories,
  ) async {
    asked.add(categories);
    return const PoiPage(points: [], truncated: false);
  }
}

void main() {
  Future<(PoiLayerState, List<Set<PoiCategory>>)> at(
    double zoom,
    List<PoiCategory> categories,
  ) async {
    final repository = _Repository();
    final container = ProviderContainer(
      overrides: [
        readyCameraProvider.overrideWithValue(_Camera(zoom)),
        mapModeProvider.overrideWithValue(const ExploreMode()),
        geosearchRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    categories.forEach(container.read(poiCategoriesProvider.notifier).add);
    container.listen(poiLayerProvider, (_, _) {});
    await pumpEventQueue();
    return (container.read(poiLayerProvider), repository.asked);
  }

  test('les campings se voient dès le zoom 9', () async {
    final (state, asked) = await at(9, [PoiCategory.camping]);
    expect(asked, [
      {PoiCategory.camping},
    ]);
    expect(state.zoomTooLow, isFalse);
    expect(state.someHidden, isFalse);
  });

  test('l\'eau attend le zoom 12', () async {
    final (state, asked) = await at(11, [PoiCategory.eau]);
    expect(asked, isEmpty);
    expect(state.zoomTooLow, isTrue);
  });

  test('de haut, seuls les campings sont demandés', () async {
    final both = [PoiCategory.camping, PoiCategory.eau];
    final (state, asked) = await at(10, both);
    expect(asked, [
      {PoiCategory.camping},
    ]);
    expect(state.someHidden, isTrue);

    final (closer, askedCloser) = await at(12, both);
    expect(askedCloser, [both.toSet()]);
    expect(closer.someHidden, isFalse);
  });
}
