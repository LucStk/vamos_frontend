import 'package:dartz/dartz.dart' show Either, Right;
import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_exec/gql_exec.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/data/account/auth/providers/auth_providers.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';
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
import 'package:vamos_cartographie/screens/map/scene/map_scene.dart';

PlaceResult _route(
  String name,
  String category, {
  BikesOnBoard? bikes,
  MapLatLngBounds? bbox,
}) => PlaceResult(
  id: name,
  name: name,
  subtitle: 'France',
  position: const LatLng(48, -4),
  category: category,
  bikes: bikes,
  bbox: bbox,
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

  /// D'ouest en est, par le centre de la carte.
  @override
  Future<List<List<LatLng>>> routeTrace(String id) async => const [
    [LatLng(48, -4.1), LatLng(48, -3.9)],
  ];

  @override
  Future<List<RouteStop>> routeStops(String id) async => const [];
}

final _me = UserId('me');

class _Trips extends Fake implements TripRepository {
  @override
  Future<Either<Failure, List<TripSummary>>> getMeTripsSummary() async =>
      Right([
        TripSummary(
          trip: Trip(id: TripId('alpes'), ownerId: _me, title: 'Alpes'),
          storedFiles: const [],
        ),
      ]);
}

/// Le serveur des calques : aucun dans les voyages, et il en ajoute un.
class _Layers {
  final added = <Map<String, dynamic>>[];

  Link get link => Link.function((request, [_]) {
    final name = request.operation.operationName;
    if (name == 'AddOfficialRouteLayer') added.add(request.variables);
    return Stream.value(
      Response(
        response: const {},
        data: {
          '__typename': 'Query',
          ...switch (name) {
            'FetchRouteSketches' => {'routeSketches': []},
            'FetchRouteCompositions' => {'routeCompositions': []},
            'FetchLayerFolders' => {'layerFolders': []},
            'AddOfficialRouteLayer' => {'addOfficialRouteLayer': _layer},
            _ => throw StateError('$name'),
          },
        },
      ),
    );
  });

  static final _layer = {
    '__typename': 'RouteSketch',
    'id': 'official-1',
    'title': 'EV4 – La Vélomaritime',
    'updatedAt': '2027-01-01T00:00:00+00:00',
    'nodes': [
      {
        'id': 'a',
        'point': {'lat': 48.0, 'lng': -4.1},
      },
      {
        'id': 'b',
        'point': {'lat': 48.0, 'lng': -3.9},
      },
    ],
    'edges': [
      {
        'id': 'e',
        'from': 'a',
        'to': 'b',
        'points': <Object>[],
        'sources': [
          {'at': 0, 'value': 'matched'},
        ],
        'mobilities': [
          {'at': 0, 'value': 'bike'},
        ],
      },
    ],
    'rank': null,
    'hidden': false,
    'officialRoute': {
      '__typename': 'OfficialRoute',
      'id': 'R4',
      'name': 'EV4 – La Vélomaritime',
      'category': 'route:bicycle',
    },
  };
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
  late _Layers layers;
  late ProviderContainer container;

  Future<void> show(WidgetTester tester) async {
    repository = _Repository();
    tiles = _Tiles();
    layers = _Layers();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        geosearchRepositoryProvider.overrideWithValue(repository),
        mapTilesControllerProvider.overrideWithValue(tiles),
        currentUserIdProvider.overrideWithValue(_me),
        tripRepositoryProvider.overrideWithValue(_Trips()),
        clientProvider.overrideWithValue(Client(link: layers.link)),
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

  testWidgets('une voie du popup se montre, puis s\'ajoute à un voyage', (
    tester,
  ) async {
    await show(tester);
    container
        .read(highlightedNetworkProvider.notifier)
        .toggle(NetworkHighlight.bike);
    tiles.layer = 'bike-network';
    final route = _route(
      'EV4 – La Vélomaritime',
      'route:bicycle',
      bbox: MapLatLngBounds(west: -4.1, south: 47.9, east: -3.9, north: 48.1),
    );
    repository.routes = [route];
    // La carte dessine la scène : le tracé se charge dès qu'il est choisi.
    container.listen(mapSceneProvider, (_, _) {});
    await tap(tester, centre);
    await tester.tap(find.text('EV4 – La Vélomaritime'));
    await tester.pumpAndSettle();

    // Comme choisie dans la recherche : son tracé, et plus de popup.
    expect(container.read(shownRouteProvider), route);
    expect(find.text('EV4 – La Vélomaritime'), findsNothing);

    // Toucher le tracé, et non le réseau dessous, ouvre son menu.
    repository.asked.clear();
    await tap(tester, centre + const Offset(40, 5));
    expect(repository.asked, isEmpty);
    expect(find.text('EV4 – La Vélomaritime'), findsOneWidget);
    await tester.tap(find.text('Ajouter à un voyage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpes'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }

    expect(layers.added, [
      {'tripId': 'alpes', 'routeId': route.id},
    ]);
    final sketch = container
        .read(layersStoreProvider(TripId('alpes')))
        .sketches
        .single;
    expect(sketch.officialRoute?.id, 'R4');
    expect(container.read(modeOverlayProvider), isNull);
    expect(
      container.read(notificationQueueProvider)?.message,
      'Ajouté à « Alpes »',
    );
    await tester.pump(const Duration(seconds: 4));

    // Retirer le tracé referme son menu.
    await tap(tester, centre + const Offset(40, 5));
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    expect(container.read(shownRouteProvider), isNull);
    expect(container.read(modeOverlayProvider), isNull);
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
