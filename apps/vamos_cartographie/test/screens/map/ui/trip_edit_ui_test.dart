import 'package:domain_core/domain_core.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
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
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';
import 'package:vamos_cartographie/routing/map_shell.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/hit_test_engine.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/map_screen.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/map_search_bar.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/layers_rail.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_button.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/map_style_button.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_button.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

class _Auth extends Mock implements AuthRepository {}

class _Geo extends Fake implements GeosearchRepository {
  @override
  Future<PoiPage> pointsOfInterest(
    MapLatLngBounds bounds,
    Set<PoiCategory> categories,
  ) async => const PoiPage(
    points: [
      PointOfInterest(
        id: 'node/1',
        category: PoiCategory.camping,
        name: 'Camping du Lac',
        position: _camping,
      ),
    ],
    truncated: false,
  );
}

const _camping = LatLng(40, 10);

const TripId _trip = Id('t');

StoredSketch _sketch(int i, MobilityType mobility, GeometrySource source) =>
    StoredSketch.singleEdge(
      id: Id('s$i'),
      points: [LatLng(46.0 + i, 3), LatLng(46.5 + i, 4)],
      sources: [StoredSpan(0, source)],
      mobilities: [StoredSpan(0, mobility)],
      startPoint: LatLng(46.0 + i, 2),
      updatedAt: DateTime(2027, 1, i + 1),
    );

void main() {
  late ProviderContainer container;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpEdit(WidgetTester tester, Size screen) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = screen;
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
          geosearchRepositoryProvider.overrideWithValue(_Geo()),
          storedSketchesProvider(_trip).overrideWith(
            (ref) async => [
              _sketch(0, .bike, .drawn),
              _sketch(1, .train, .computed),
              _sketch(2, .walk, .lined),
            ],
          ),
          networkTilesProvider.overrideWith((ref) async => null),
          storedCompositionsProvider(
            _trip,
          ).overrideWith((ref) async => const []),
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
    container = ProviderScope.containerOf(
      tester.element(find.byType(MapScreen)),
    );
    container
        .read(appModeMachineProvider.notifier)
        .apply(Transition.to(const TripEditMode(_trip)));
    await settle(tester);
    expect(find.byType(TripEditUi), findsOneWidget);
  }

  testWidgets('la recherche en haut, les outils au-dessus des calques', (
    tester,
  ) async {
    await pumpEdit(tester, const Size(360, 740));

    // Le retour au voyage, et non le compte.
    expect(find.byType(AccountButton), findsNothing);
    expect(
      find.descendant(
        of: find.byType(MapSearchBar),
        matching: find.byTooltip('Retour au voyage'),
      ),
      findsOneWidget,
    );

    final rail = tester.getRect(find.byType(LayersRail));
    final style = tester.getRect(find.byType(MapStyleButton));
    final pencil = tester.getRect(find.byTooltip('Crayon'));
    final eraser = tester.getRect(find.byTooltip('Gomme'));
    final undo = tester.getRect(find.byTooltip('Annuler'));
    final redo = tester.getRect(find.byTooltip('Rétablir'));
    final location = tester.getRect(find.byType(UserLocationButton));
    for (final r in [style, pencil, eraser, undo, redo]) {
      expect(r.bottom, lessThanOrEqualTo(rail.top));
    }
    expect(style.right, lessThan(pencil.left));
    expect(eraser.right, lessThan(undo.left));
    expect(redo.right, lessThanOrEqualTo(360 - 12));
    expect(location.bottom, lessThan(undo.top));
    expect(location.right, 360 - 12);
  });

  testWidgets('un outil en main tient sur un petit écran', (tester) async {
    await pumpEdit(tester, const Size(360, 740));
    await tester.tap(find.byTooltip('Lignes'));
    await settle(tester);
    expect(container.read(mapModeProvider), isA<SketchLining>());
    final mobility = find.byTooltip('Mobilité').hitTestable();
    expect(mobility, findsOneWidget);
    expect(
      tester.getRect(find.byTooltip('Gomme')).right,
      lessThan(tester.getRect(find.byTooltip('Annuler')).left),
    );
  });

  testWidgets('l’appui long sur un calque se voit au-dessus du doigt', (
    tester,
  ) async {
    await pumpEdit(tester, const Size(360, 740));
    final layer = find.byTooltip('Calque 1');
    final at = tester.getCenter(layer);

    // Un toucher bref ne montre pas la bulle.
    final finger = await tester.startGesture(at);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final bubble = find.ancestor(
      of: find.byType(CircularProgressIndicator),
      matching: find.byType(Material),
    );
    expect(tester.getRect(bubble.first).bottom, lessThan(at.dy - 40));
    expect(find.byTooltip('Fermer la sélection'), findsNothing);

    // Pris : la barre de sélection s'ouvre, la bulle reste jusqu'au lâcher.
    await tester.pump(kLongPressTimeout);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byIcon(Icons.check_box), findsNWidgets(2));
    await finger.up();
    await settle(tester);
    expect(bubble, findsNothing);
    expect(find.byIcon(Icons.check_box), findsOneWidget);
  });

  testWidgets('la recherche montre les points d’intérêt, comme Explorer', (
    tester,
  ) async {
    await pumpEdit(tester, const Size(360, 740));
    final camera = container.read(mapCameraProvider);
    camera.mapController.move(_camping, 14);

    await tester.tap(find.text('Lieu, camping, personne…'));
    await settle(tester);
    expect(find.text('Voyages des utilisateurs'), findsOneWidget);
    await tester.tap(find.text('Campings'));
    await settle(tester);
    expect(find.widgetWithText(InputChip, 'Campings'), findsOneWidget);

    // Touché sans outil, il dit ce qu'il est.
    final at = camera.worldToScreen(camera.latLngToWorldOffset(_camping)).value;
    await tester.tapAt(at);
    await settle(tester);
    expect(find.text('Camping du Lac'), findsOneWidget);
    expect(container.read(modeOverlayProvider), isNotNull);
    await tester.tapAt(const Offset(40, 300));
    await settle(tester);
    expect(find.text('Camping du Lac'), findsNothing);

    // Sous un outil, le doigt le traverse.
    container
        .read(appModeMachineProvider.notifier)
        .apply(Transition.to(const SketchLining(_trip)));
    await settle(tester);
    expect(container.read(poiLayerProvider).points, hasLength(1));
    expect(
      container.read(hitTesterProvider).hitTest(offset: ScreenOffset(at)),
      isNull,
    );
  });

  testWidgets('le bouton du fond de carte propose les réseaux', (tester) async {
    await pumpEdit(tester, const Size(360, 740));
    await tester.tap(find.byType(MapStyleButton));
    await settle(tester);
    await tester.tap(find.text('Pistes cyclables'));
    await settle(tester);
    expect(container.read(highlightedNetworkProvider), NetworkHighlight.bike);
    expect(find.text('La Vélodyssée'), findsOneWidget);
  });

  testWidgets('glisser avant la fin de l’appui long ne montre rien', (
    tester,
  ) async {
    await pumpEdit(tester, const Size(360, 740));
    final finger = await tester.startGesture(
      tester.getCenter(find.byTooltip('Calque 1')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await finger.moveBy(const Offset(40, 0));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await finger.up();
    await settle(tester);
    expect(find.byIcon(Icons.check_box), findsNothing);
  });
}
