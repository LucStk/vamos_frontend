import 'package:dartz/dartz.dart' show Either, Right;
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_editor/path_editor.dart' show MobilityType;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/discovery/atlas/providers/atlas_repository_provider.dart';
import 'package:vamos_cartographie/data/discovery/feed/providers/trip_feed_repository_provider.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/favorite_trips_providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/follow_providers.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/editor_profile_page.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/user_trips_provider.dart';
import 'package:vamos_cartographie/routing/app_router.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/screens/atlas/atlas_screen.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_camera_provider.dart';
import 'package:vamos_cartographie/screens/atlas/territory_map/plate_view.dart';
import 'package:vamos_cartographie/screens/discover/discover_screen.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_card.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_grid_card.dart';

class _Auth extends Mock implements AuthRepository {}

const _owner = UserProfile(id: Id('u'), profileName: 'Ana', bio: '');

const _bob = UserProfile(id: Id('b'), profileName: 'Bob', bio: '');

class _Following extends UserFollowing {
  @override
  Future<List<UserProfile>> build(UserId userId) async => const [];
}

class _Me extends MeNotifier {
  @override
  Future<Me?> build() async => const Me(id: Id('u'), profile: _owner);
}

final _trips = [
  for (var i = 0; i < 20; i++)
    DiscoveredTrip(
      summary: TripSummary(
        trip: Trip(id: Id('t$i'), title: 'Voyage $i', ownerId: _owner.id),
        storedFiles: const [],
      ),
      owner: _owner,
      score: 1,
      preview: const [
        [LatLng(45, 1), LatLng(46, 2)],
      ],
      daysCount: 2,
      lengthM: 12000,
      mainMobility: null,
    ),
];

class _Atlas implements AtlasRepository {
  @override
  Stream<Either<Failure, TerritoryAtlas>> territoryAtlas() => Stream.value(
    Right(
      TerritoryAtlas.of('1', const [
        StoredTerritory(
          id: Id('fr'),
          parentId: null,
          name: 'France',
          level: TerritoryLevel.country,
          bounds: MapLatLngBounds(south: 42, west: -4, north: 51, east: 8),
          colorIndex: 0,
          parts: [],
        ),
      ]),
    ),
  );

  /// Les filtres de la dernière demande.
  TripDiscoveryFilters? asked;

  @override
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset = 0,
    int limit = 20,
  }) async {
    asked = filters;
    return Right(
      AtlasTripPage(trips: _trips, totalCount: _trips.length, hasMore: false),
    );
  }
}

class _Feed implements TripFeedRepository {
  @override
  Future<Either<Failure, TripFeedPage>> tripFeed(
    TripFeedTab tab, {
    int offset = 0,
    int limit = 20,
  }) async => Right(TripFeedPage(trips: _trips, hasMore: false));
}

Finder cards({required bool compact}) =>
    find.byWidgetPredicate((w) => w is TripGridCard && w.compact == compact);

void main() {
  Future<GoRouter> pumpTabs(
    WidgetTester tester, {
    UserId? me,
    _Atlas? atlas,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = _Auth();
    when(() => auth.currentUser).thenReturn(null);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          currentUserIdProvider.overrideWithValue(me),
          if (me != null) ...[
            loadUserTripsProvider(me).overrideWith((ref) async {}),
            userTripSummariesProvider(
              me,
            ).overrideWith((ref) => [_trips.first.summary]),
            loadFavoriteTripsProvider(
              me,
            ).overrideWith((ref) => const AsyncData(null)),
            favoriteTripSummariesProvider(
              me,
            ).overrideWith((ref) => [_trips[7].summary]),
            userFollowersProvider(me).overrideWith((ref) async => [_bob]),
            userFollowingProvider(me).overrideWith(_Following.new),
          ],
          atlasRepositoryProvider.overrideWithValue(atlas ?? _Atlas()),
          tripFeedRepositoryProvider.overrideWithValue(_Feed()),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router = ref.watch(routerProvider),
          ),
        ),
      ),
    );

    return router;
  }

  testWidgets('les onglets sont prêts avant d’être ouverts', (tester) async {
    final router = await pumpTabs(tester);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(AtlasScreen), findsNothing);
    for (final tab in [AtlasScreen, DiscoverScreen]) {
      expect(
        find.descendant(
          of: find.byType(tab, skipOffstage: false),
          matching: find.text('Voyage 0', skipOffstage: false),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    }

    // Passé la préparation, un onglet caché se met en pause.
    bool awake(Type tab) => TickerMode.getValuesNotifier(
      tester.element(find.byType(tab, skipOffstage: false)),
    ).value.enabled;
    expect(awake(AtlasScreen), isTrue);
    await tester.pump(const Duration(seconds: 10));
    expect(awake(AtlasScreen), isFalse);

    router.go('/atlas');
    await tester.pump();
    expect(awake(AtlasScreen), isTrue);
    expect(awake(DiscoverScreen), isFalse);
  });

  testWidgets('un onglet quitté reste monté, sans garder le clavier', (
    tester,
  ) async {
    final router = await pumpTabs(tester);

    Future<void> open(String path) async {
      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await open('/atlas');
    final atlas = tester.state(find.byType(AtlasScreen));
    await tester.tap(find.byType(TextField).hitTestable());
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await open('/decouverte');
    expect(find.byType(DiscoverScreen), findsOneWidget);
    expect(find.byType(AtlasScreen), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);

    await open('/atlas');
    expect(tester.state(find.byType(AtlasScreen)), same(atlas));
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('changer d’onglet fond l’un dans l’autre, la barre immobile', (
    tester,
  ) async {
    final router = await pumpTabs(tester);
    await tester.pump(const Duration(seconds: 1));
    router.go('/atlas');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    router.go('/decouverte');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(AtlasScreen), findsOneWidget);
    expect(find.byType(DiscoverScreen), findsOneWidget);
    expect(tester.getTopLeft(find.byType(TabBar)).dx, greaterThan(0));
    final bar = find.descendant(
      of: find.byType(DiscoverScreen),
      matching: find.byType(MapSwitchBar),
    );
    expect(tester.getTopLeft(bar).dx, 0);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byType(AtlasScreen), findsNothing);
    expect(tester.getTopLeft(find.byType(TabBar)).dx, 0);
  });

  testWidgets('l’Atlas passe en liste compacte, au même voyage', (
    tester,
  ) async {
    final router = await pumpTabs(tester);
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    router.go('/atlas');
    await settle();
    expect(cards(compact: false), findsWidgets);
    expect(cards(compact: true), findsNothing);

    // Une ligne de cartes plus bas : le voyage 2 est en haut.
    final step =
        tester.getTopLeft(find.text('Voyage 2')).dy -
        tester.getTopLeft(find.text('Voyage 0')).dy;
    final list = tester.widget<GridView>(
      find.descendant(
        of: find.byType(AtlasScreen),
        matching: find.byType(GridView),
      ),
    );
    list.controller!.jumpTo(step + 5);
    await settle();

    await tester.tap(find.byTooltip('Afficher en liste compacte'));
    await settle();
    expect(cards(compact: false), findsNothing);
    final rows = cards(compact: true);
    expect(tester.widget<TripGridCard>(rows.hitTestable().first).badge, 3);
    expect(tester.getSize(rows.first).width, greaterThan(350));

    await tester.tap(find.byTooltip('Afficher en cartes'));
    await settle();
    expect(cards(compact: true), findsNothing);
    expect(find.text('Voyage 2').hitTestable(), findsOneWidget);
  });

  testWidgets('Home montre ses voyages, ou invite à se connecter', (
    tester,
  ) async {
    Future<void> openHome({UserId? me}) async {
      await tester.pumpWidget(const SizedBox());
      final router = await pumpTabs(tester, me: me);
      router.go('/home');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    await openHome();
    expect(find.text('Se connecter'), findsOneWidget);

    await openHome(me: _owner.id);
    expect(find.text('Se connecter'), findsNothing);
    expect(find.text('Créer un voyage'), findsOneWidget);
    expect(find.text('Voyage 0').hitTestable(), findsOneWidget);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('le choix compact vaut pour la Découverte et Home', (
    tester,
  ) async {
    final router = await pumpTabs(tester, me: _owner.id);
    router.go('/decouverte');
    await settle(tester);

    // Une ligne de cartes plus bas : le voyage 2 est en haut, et y reste.
    final list = tester.widget<CustomScrollView>(
      find.byKey(const PageStorageKey(TripFeedTab.forYou)),
    );
    final step =
        tester.getTopLeft(find.text('Voyage 2')).dy -
        tester.getTopLeft(find.text('Voyage 0')).dy;
    list.controller!.jumpTo(step + 12);
    await settle(tester);
    await tester.tap(find.byTooltip('Afficher en liste compacte'));
    await settle(tester);
    final first = tester.widget<TripGridCard>(
      cards(compact: true).hitTestable().first,
    );
    expect(first.trip.id, _trips[2].id);

    router.go('/home');
    await settle(tester);
    expect(find.text('Créer un voyage'), findsOneWidget);
    final mine = tester.widget<TripCard>(find.byType(TripCard).hitTestable());
    expect(mine.compact, isTrue);
    expect(find.byTooltip('Options du voyage'), findsOneWidget);

    await tester.tap(find.byTooltip('Afficher en cartes').hitTestable());
    await settle(tester);
    expect(
      tester.widget<TripCard>(find.byType(TripCard).hitTestable()).compact,
      isFalse,
    );
  });

  testWidgets('un appui sur un tracé de l’Atlas ouvre son voyage', (
    tester,
  ) async {
    final router = await pumpTabs(tester);
    router.go('/atlas');
    await settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AtlasScreen)),
    );
    final camera = container.read(atlasCameraProvider);
    Offset screen(LatLng at) =>
        tester.getTopLeft(find.byType(PlateView)) +
        camera.worldToScreen(camera.latLngToWorldOffset(at)).value;

    // Loin du tracé : rien ne s'ouvre.
    await tester.tapAt(screen(const LatLng(45.5, 1.5)) + const Offset(80, 0));
    await settle(tester);
    expect(container.read(mapModeProvider), isA<ExploreMode>());

    // Entre les deux points du tracé, à quelques pixels.
    await tester.tapAt(screen(const LatLng(45.5, 1.5)) + const Offset(6, 0));
    await tester.pump(const Duration(milliseconds: 400));
    final mode = container.read(mapModeProvider);
    expect(mode, isA<TripMode>());
    expect(container.read(tripOpenedFromProvider).location, '/atlas');
    await settle(tester);
  });

  testWidgets('les filtres de l’Atlas partent au serveur, et s’effacent', (
    tester,
  ) async {
    final atlas = _Atlas();
    final router = await pumpTabs(tester, atlas: atlas);
    router.go('/atlas');
    await settle(tester);
    expect(atlas.asked, TripDiscoveryFilters.none);

    await tester.tap(find.byTooltip('Filtrer les voyages'));
    await settle(tester);
    await tester.tap(find.text('Vélo'));
    final days = find.byType(RangeSlider).first;
    await tester.timedDragFrom(
      tester.getTopRight(days) + Offset(-24, tester.getSize(days).height / 2),
      Offset(-tester.getSize(days).width / 2 + 24, 0),
      const Duration(milliseconds: 300),
    );
    await settle(tester);
    expect(find.text('Jusqu\'à 6 jours'), findsOneWidget);
    await tester.tap(find.text('Appliquer'));
    await settle(tester);
    expect(
      atlas.asked,
      const TripDiscoveryFilters(mobilities: {MobilityType.bike}, maxDays: 6),
    );

    // Rouverts, ils sont comme on les a laissés.
    await tester.tap(find.byTooltip('Filtrer les voyages'));
    await settle(tester);
    expect(find.text('Jusqu\'à 6 jours'), findsOneWidget);
    await tester.tap(find.text('Réinitialiser'));
    await settle(tester);
    expect(atlas.asked, TripDiscoveryFilters.none);
  });

  testWidgets('les onglets du profil sont dans Home, plus dans Mon profil', (
    tester,
  ) async {
    final router = await pumpTabs(tester, me: _owner.id);
    router.go('/home');
    await settle(tester);
    expect(find.text('Créer un voyage'), findsOneWidget);

    Future<void> open(String tab) async {
      await tester.ensureVisible(find.widgetWithText(Tab, tab));
      await tester.tap(find.widgetWithText(Tab, tab));
      await settle(tester);
    }

    await open('Favoris');
    expect(find.text('Voyage 7').hitTestable(), findsOneWidget);
    await open('Abonnés');
    expect(find.text('Bob').hitTestable(), findsOneWidget);
    await open('Abonnements');
    expect(find.text("Aucun abonnement pour l'instant."), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [meProvider.overrideWith(_Me.new)],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EditorProfilePage(),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
  });
}
