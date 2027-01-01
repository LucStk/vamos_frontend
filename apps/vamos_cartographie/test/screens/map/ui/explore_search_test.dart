import 'dart:convert';

import 'package:dartz/dartz.dart' show Either, Right;
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_profile_application/domain/domain.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/user_profile_repository.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';
import 'package:vamos_cartographie/data/discovery/discovery/discovery_repository_provider.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:go_router/go_router.dart';
import 'package:vamos_cartographie/routing/map_shell.dart';
import 'package:trip_map_modes/trip_map_modes.dart' show searchResultMarkerSlot;
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_search_bar.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_panel.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_button.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_panel.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_button.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

class _Auth extends Mock implements AuthRepository {}

class _Geo extends Mock implements GeosearchRepository {}

class _Users extends Mock implements UserProfileRepository {}

class _Discovery implements DiscoveryRepository {
  int calls = 0;

  @override
  Future<Either<Failure, List<DiscoveryTileResult>>> discoverTrips(
    Iterable<DiscoveryTile> tiles,
    TripDiscoveryFilters filters, {
    int perTile = 12,
  }) async {
    calls++;
    return Right([
      for (final tile in tiles)
        DiscoveryTileResult(tile: tile, trips: const []),
    ]);
  }
}

const _paris = PlaceResult(
  id: 'N1',
  name: 'Paris',
  subtitle: 'Île-de-France, France',
  position: LatLng(48.85, 2.35),
  category: 'place:city',
  bbox: MapLatLngBounds(south: 48.8, west: 2.2, north: 48.9, east: 2.5),
);

void main() {
  late _Discovery discovery;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = _Auth();
    when(() => auth.currentUser).thenReturn(null);
    when(() => auth.authStateChanges).thenAnswer((_) => Stream.value(null));
    final geo = _Geo();
    when(() => geo.search(any(), origin: any(named: 'origin'))).thenAnswer(
      (_) async => const SearchResponse(isCategory: false, results: [_paris]),
    );
    final users = _Users();
    when(() => users.searchUsers(any(), limit: any(named: 'limit'))).thenAnswer(
      (_) async => const Right([
        UserProfile(id: Id('u'), profileName: 'Parvati', bio: ''),
      ]),
    );
    discovery = _Discovery();

    // La carte seule : sans les autres onglets, qui demandent leurs données.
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
          geosearchRepositoryProvider.overrideWithValue(geo),
          userProfileRepositoryProvider.overrideWithValue(users),
          discoveryRepositoryProvider.overrideWithValue(discovery),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: AppTheme.light(),
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    container = ProviderScope.containerOf(
      tester.element(find.byType(ExploreSearchBar)),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openSearch(WidgetTester tester) async {
    await tester.tap(find.text('Lieu, camping, personne…'));
    await settle(tester);
    expect(find.byType(SearchPanel), findsOneWidget);
  }

  Future<void> closeSearch(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Retour').hitTestable());
    await settle(tester);
    expect(find.byType(SearchPanel), findsNothing);
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'une barre du compte au bord droit, la position en bas à droite',
    (tester) async {
      await pumpApp(tester);
      final bar = tester.getRect(
        find
            .ancestor(
              of: find.byType(AccountButton),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(bar.left, 16);
      expect(bar.right, 390 - 16);
      expect(tester.getRect(find.byType(AccountButton)).left, bar.left);

      final location = tester.getCenter(find.byType(UserLocationButton));
      expect(location.dx, greaterThan(330));
      expect(location.dy, greaterThan(600));

      await tester.tap(find.byType(AccountButton));
      await settle(tester);
      expect(find.byType(AccountPanel), findsOneWidget);
      await tester.tapAt(const Offset(380, 400));
      await settle(tester);
      expect(find.byType(AccountPanel), findsNothing);
    },
  );

  testWidgets('le champ s’ouvre à la place de la barre, et se referme', (
    tester,
  ) async {
    await pumpApp(tester);
    final bar = tester.getRect(
      find
          .ancestor(
            of: find.byType(AccountButton),
            matching: find.byType(Material),
          )
          .first,
    );
    await openSearch(tester);
    final field = tester.getRect(
      find
          .ancestor(
            of: find.byType(TextField).hitTestable(),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(field, bar);

    await closeSearch(tester);
  });

  testWidgets('une recherche type et les voyages s’affichent sur la carte', (
    tester,
  ) async {
    await pumpApp(tester);
    await settle(tester);
    expect(discovery.calls, 0);

    await openSearch(tester);
    expect(find.text('Recherches récentes'), findsNothing);
    await tester.tap(find.text('Campings'));
    await settle(tester);
    expect(find.byType(SearchPanel), findsNothing);
    expect(container.read(poiCategoriesProvider), {PoiCategory.camping});

    await openSearch(tester);
    await tester.tap(find.text('Voyages des utilisateurs'));
    await settle(tester);
    expect(discovery.calls, greaterThan(0));
    expect(find.widgetWithText(InputChip, 'Voyages'), findsOneWidget);

    container.read(poiCategoriesProvider.notifier).remove(PoiCategory.camping);
    await settle(tester);
    final status = find.text('Aucun voyage dans cette zone');
    expect(status, findsOneWidget);
    expect(tester.getRect(status).bottom, lessThan(200));

    await tester.tap(find.byTooltip('Supprimer'));
    await settle(tester);
    expect(container.read(tripsShownProvider), isFalse);
  });

  testWidgets('lieux et personnes ensemble ; le lieu choisi est retenu', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSearch(tester);
    await tester.enterText(find.byType(TextField).hitTestable(), 'par');
    await settle(tester);
    expect(find.text('Parvati'), findsOneWidget);
    await tester.tap(find.text('Paris'));
    await settle(tester);
    expect(find.byType(SearchPanel), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('recent_searches')!) as List;
    expect(saved.single['name'], 'Paris');

    await openSearch(tester);
    expect(find.text('Recherches récentes'), findsOneWidget);
    expect(find.textContaining('Paris'), findsOneWidget);
    await tester.tap(find.text('Effacer'));
    await settle(tester);
    expect(find.textContaining('Paris'), findsNothing);
    await closeSearch(tester);
  });

  testWidgets('le pin d’un lieu cherché ouvre un menu', (tester) async {
    await pumpApp(tester);
    await openSearch(tester);
    await tester.enterText(find.byType(TextField).hitTestable(), 'par');
    await settle(tester);
    await tester.tap(find.text('Paris'));
    await settle(tester);
    await settle(tester);

    final marker = container.read(modeSlotProvider(searchResultMarkerSlot))!;
    final at = container.read(mapCameraProvider).worldToScreen(marker.point);
    // Sur la tête de la punaise, au-dessus de sa pointe.
    await tester.tapAt(at.value - const Offset(0, 14));
    await settle(tester);
    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('Commencer un voyage ici'), findsOneWidget);

    await tester.tap(find.text('Retirer'));
    await settle(tester);
    expect(find.text('Commencer un voyage ici'), findsNothing);
    expect(container.read(modeSlotProvider(searchResultMarkerSlot)), isNull);
  });

  testWidgets('les recherches retenues reviennent au lancement', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'recent_searches': jsonEncode([
        {
          'id': 'R1',
          'name': 'GR 10',
          'subtitle': 'France',
          'lat': 42.8,
          'lon': 0.6,
          'category': 'route:hiking',
          'bikes': null,
          'bbox': [42, -2, 43, 3],
        },
      ]),
    });
    await pumpApp(tester);
    await openSearch(tester);
    expect(find.textContaining('GR 10'), findsOneWidget);
    await closeSearch(tester);
  });
}
