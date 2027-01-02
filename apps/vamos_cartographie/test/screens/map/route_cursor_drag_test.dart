import 'package:dartz/dartz.dart' show Either, Right, Unit, unit;
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_editor/path_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart' hide Overlay;
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/routing/map_shell.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';
import 'package:vamos_cartographie/screens/map/map_screen.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_item.dart';
import 'package:vamos_cartographie/screens/map/scene/map_scene.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

class _Auth extends Mock implements AuthRepository {}

/// Le serveur des calques : deux calques bout à bout, et toujours d'accord.
class _Layers extends Fake implements LayersRepository<TripId> {
  @override
  Future<Either<Failure, LayersRead>> fetch(TripId owner) async => Right((
    sketches: _sketches,
    arrangement: const (
      order: <String>[],
      hidden: <String>{},
      folders: <LayerFolder>[],
    ),
    compositions: const <StoredComposition>[],
  ));

  @override
  Future<Either<Failure, Unit>> saveSketch(TripId o, StoredSketch s) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> removeSketch(
    TripId o,
    Id<StoredSketch> id,
  ) async => const Right(unit);
}

class _LayersStore extends LayersStoreNotifier {
  @override
  final LayersRepository<TripId> layersRepo = _Layers();
}

const TripId _trip = Id('t');

/// Le sommet [i] d'une ligne vers l'est, à 45° de latitude.
LatLng _at(int i) => LatLng(45, 5 + i * 0.001);

StoredSketch _layer(String id, int from, int to, MobilityType mobility) =>
    StoredSketch.singleEdge(
      id: Id(id),
      startPoint: _at(from),
      points: [for (var i = from + 1; i <= to; i++) _at(i)],
      sources: const [StoredSpan(0, GeometrySource.matched)],
      mobilities: [StoredSpan(0, mobility)],
      updatedAt: DateTime(2026),
    );

final _sketches = [
  _layer('a', 0, 20, MobilityType.bike),
  _layer('b', 20, 60, MobilityType.train),
];

void main() {
  testWidgets('la fin de la route suit le doigt, sans refaire les calques', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = _Auth();
    when(() => auth.currentUser).thenReturn(null);
    when(() => auth.authStateChanges).thenAnswer((_) => Stream.value(null));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const MapShell(onMap: true, overlay: SizedBox()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          currentUserIdProvider.overrideWithValue(null),
          networkTilesProvider.overrideWith((ref) async => null),
          layersStoreProvider(_trip).overrideWith(_LayersStore.new),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MapScreen)),
    );

    // La route suit le premier calque, puis le second jusqu'au sommet 30.
    final source = RouteSource(
      pieces: const [RoutePiece('a'), RoutePiece('b')],
      cursor: RouteCursor(1, _at(30), 0.25),
    );
    container
        .read(routeStoreProvider(_trip).notifier)
        .updateState(
          RouteStore.fromRemote(
            route: RouteRemoteModel(
              id: _trip,
              geometry: const [],
              startPoint: _at(0),
              source: source,
            ),
          ).derivedFromLayers(source.derive(_sketches), source),
        );
    final camera = container.read(mapCameraProvider);
    camera.mapController.move(_at(30), 13);
    container
        .read(appModeMachineProvider.notifier)
        .apply(Transition.to(const TripEditMode(_trip)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    RouteStore route() => container.read(routeStoreProvider(_trip));
    double end() => route().route!.current.geometry.last.longitude;
    List<StoredSketchItem> layers() => container
        .read(sceneItemsProvider(camera))
        .whereType<StoredSketchItem>()
        .toList();
    Offset onScreen(LatLng at) =>
        camera.worldToScreen(camera.latLngToWorldOffset(at)).value;

    final drawn = layers();
    final spans = route().mobilitySpans.store.keys.toSet();
    expect(drawn, hasLength(2));
    final finger = await tester.startGesture(onScreen(_at(30)));
    await finger.moveBy(const Offset(25, 0));
    // En avant, puis en arrière jusque sur le premier calque.
    for (final i in [36, 40, 25, 22, 18]) {
      await finger.moveTo(onScreen(_at(i)) + const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
      expect(end(), closeTo(_at(i).longitude, 1e-6));
      expect(spans, containsAll(route().mobilitySpans.store.keys));
      final now = layers();
      for (final (k, item) in drawn.indexed) {
        expect(now[k], same(item));
      }
    }
    await finger.cancel();
    await tester.pump();
    expect(end(), closeTo(_at(30).longitude, 1e-6));
  });
}
