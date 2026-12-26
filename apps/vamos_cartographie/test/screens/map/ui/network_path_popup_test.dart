import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/geosearch_failures.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/map_gesture_handler.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_paths.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';

PlaceResult _route(String name, String category, {BikesOnBoard? bikes}) =>
    PlaceResult(
      id: name,
      name: name,
      subtitle: 'France',
      position: const LatLng(48, -4),
      category: category,
      bikes: bikes,
    );

class _Repository extends Fake implements GeosearchRepository {
  final asked = <(LatLng, RouteKind, double)>[];
  Object? failure;
  List<PlaceResult> routes = [];

  @override
  Future<List<PlaceResult>> routesAt(
    LatLng position,
    RouteKind kind, {
    required double radiusM,
  }) async {
    asked.add((position, kind, radiusM));
    if (failure case final failure?) throw failure;
    return routes;
  }
}

/// Dessine la couche [layer] partout, ou rien.
class _Tiles extends Fake implements vt.VectorTileLayerController {
  String? layer;

  @override
  List<vt.RenderedFeature> queryRenderedFeaturesInRect(
    Rect rect, {
    Iterable<String>? layerIds,
  }) => [
    if (layerIds!.contains(layer))
      vt.RenderedFeature(
        layerId: layer!,
        source: '',
        sourceLayer: '',
        id: null,
        properties: const {},
        geometryType: 'LineString',
      ),
  ];
}

void main() {
  late _Repository repository;
  late _Tiles tiles;
  late ProviderContainer container;

  Future<void> show(WidgetTester tester) async {
    repository = _Repository();
    tiles = _Tiles();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        geosearchRepositoryProvider.overrideWithValue(repository),
        mapTilesControllerProvider.overrideWithValue(tiles),
      ],
    );
    addTearDown(container.dispose);
    final camera = container.read(mapCameraProvider);
    final gestures = container.read(mapGestureHandlerProvider.notifier);
    container.listen(mapGestureHandlerProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Stack(
            children: [
              Listener(
                onPointerDown: gestures.onPointerDown,
                onPointerUp: gestures.onPointerUp,
                child: FlutterMap(
                  mapController: camera.mapController,
                  options: MapOptions(
                    onMapReady: camera.markReady,
                    initialCenter: const LatLng(48, -4),
                    initialZoom: 10,
                  ),
                  children: const [],
                ),
              ),
              const ExploreMenu(),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Offset at) async {
    await tester.tapAt(at, kind: PointerDeviceKind.touch);
    // Le moteur attend de savoir si c'est un double tap.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  const centre = Offset(400, 300);

  testWidgets('toucher une véloroute donne tous ses noms', (tester) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bike);
    tiles.layer = 'bike-network';
    repository.routes = [
      _route('EV4 – La Vélomaritime', 'route:bicycle'),
      _route('EV4 – EuroVelo 4', 'route:bicycle'),
    ];
    await tap(tester, centre);

    expect(find.text('EV4 – La Vélomaritime'), findsOneWidget);
    expect(find.text('EV4 – EuroVelo 4'), findsOneWidget);
    final (position, kind, radius) = repository.asked.single;
    expect(position.latitude, closeTo(48, 0.01));
    expect(position.longitude, closeTo(-4, 0.01));
    expect(kind, RouteKind.bicycle);
    // Six pixels au zoom 10.
    expect(radius, closeTo(614, 5));

    // Changer de réseau referme le popup.
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bus);
    await tester.pumpAndSettle();
    expect(find.text('EV4 – La Vélomaritime'), findsNothing);
  });

  testWidgets('une ligne de bus dit si elle prend les vélos', (tester) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bus);
    tiles.layer = 'bus-network';
    repository.routes = [_route('12', 'route:bus', bikes: BikesOnBoard.yes)];
    await tap(tester, centre);
    expect(find.text('12'), findsOneWidget);
    expect(find.byTooltip('Vélos acceptés'), findsOneWidget);
  });

  testWidgets('rien à toucher : ni popup, ni requête', (tester) async {
    await show(tester);
    // Aucun réseau mis en avant.
    tiles.layer = 'bike-network';
    await tap(tester, centre);
    // Un réseau, mais pas de chemin sous le doigt.
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bike);
    tiles.layer = null;
    await tap(tester, centre);

    expect(container.read(highlightedNetworkProvider), NetworkHighlight.bike);
    expect(repository.asked, isEmpty);
    expect(find.byType(Material), findsNothing);
  });

  testWidgets('une simple piste cyclable ne demande rien au serveur', (
    tester,
  ) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bike);
    tiles.layer = 'bike-way';
    await tap(tester, centre);
    expect(find.textContaining('Piste cyclable'), findsOneWidget);
    expect(repository.asked, isEmpty);
  });

  testWidgets('sans nom, ou sans réponse, le popup le dit', (tester) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.ferry);
    tiles.layer = 'ferry-network';
    await tap(tester, centre);
    expect(find.text('Aucun nom connu pour ce tracé'), findsOneWidget);

    // Toucher ailleurs déplace le popup.
    repository.failure = const SearchUnavailableFailure();
    await tap(tester, const Offset(200, 200));
    expect(find.text('Aucun nom connu pour ce tracé'), findsNothing);
    expect(find.textContaining('indisponible'), findsOneWidget);
  });

  testWidgets('le popup reste dans l\'écran', (tester) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.walk);
    tiles.layer = 'walk-network';
    repository.routes = [
      for (var i = 0; i < 20; i++) _route('GR $i', 'route:hiking'),
    ];
    await tap(tester, const Offset(5, 10));
    final popup = tester.getRect(find.byType(Material).first);
    expect(popup.left, greaterThanOrEqualTo(0));
    expect(popup.top, greaterThan(10));
    expect(popup.height, lessThanOrEqualTo(240));
  });
}
