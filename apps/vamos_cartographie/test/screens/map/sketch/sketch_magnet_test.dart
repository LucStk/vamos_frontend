import 'dart:async';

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
import 'package:tile_analysis/matching.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart' hide Overlay;
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/routing/map_shell.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';
import 'package:vamos_cartographie/screens/map/map_screen.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/sketch_magnet.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/stroke_matcher.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

class _Auth extends Mock implements AuthRepository {}

/// Le serveur des calques : vide, et toujours d'accord.
class _Layers extends Fake implements LayersRepository<TripId> {
  @override
  Future<Either<Failure, LayersRead>> fetch(TripId owner) async => const Right((
    sketches: <StoredSketch>[],
    arrangement: (
      order: <String>[],
      hidden: <String>{},
      folders: <LayerFolder>[],
    ),
    compositions: <StoredComposition>[],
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
const _home = LatLng(45, 5);

MatchResult _result(List<LatLng> points, {double matched = 100}) => MatchResult(
  sections: [MatchedSection(matched: matched > 0, points: points)],
  stats: MatchStats(
    sigma: 8,
    samples: 2,
    tiles: 1,
    lines: 1,
    nodes: 2,
    edges: 1,
    searches: 1,
    matchedLength: matched,
    unmatchedLength: 0,
    decodeMs: 0,
    graphMs: 0,
    matchMs: 0,
  ),
);

void main() {
  late ProviderContainer container;

  /// Les recalages demandés : le trait, et de quoi y répondre.
  late List<(List<LatLng>, Completer<MatchResult>)> asked;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// L'édition ouverte, le crayon en main, posé au milieu de l'écran.
  Future<void> pumpPencil(WidgetTester tester) async {
    asked = [];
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
          strokeMatcherProvider.overrideWithValue((line, _, _) {
            final answer = Completer<MatchResult>();
            asked.add((line, answer));
            return answer.future;
          }),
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
    final camera = container.read(mapCameraProvider);
    camera.mapController.move(_home, 14);
    container
        .read(appModeMachineProvider.notifier)
        .apply(Transition.to(const SketchEdition(_trip)));
    await settle(tester);
    container
        .read(sketchEditorProvider(_trip).notifier)
        .dispatch(
          .start(
            RouteSketchAnchor(
              spot: const RouteEndSpot(),
              point: camera.latLngToWorldOffset(_home),
            ),
          ),
        );
    await settle(tester);
  }

  SketchDraft draft() => container.read(sketchEditorProvider(_trip)).draft!;
  MagnetState magnet() => container.read(sketchMagnetProvider(_trip));

  /// Un trait au doigt, depuis le crayon.
  Future<void> draw(WidgetTester tester, Offset by) async {
    final camera = container.read(mapCameraProvider);
    final finger = await tester.startGesture(
      camera.worldToScreen(draft().tip).value,
    );
    for (var i = 0; i < 6; i++) {
      await finger.moveBy(by / 6);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await settle(tester);
  }

  testWidgets('un trait levé se pose sur la route, Annuler le rend', (
    tester,
  ) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -90));
    final drawn = draft().points.length;
    expect(drawn, greaterThan(1));
    expect(asked, hasLength(1));
    expect(asked.single.$1, hasLength(drawn + 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    asked.single.$2.complete(_result(const [_home, LatLng(45.01, 5)]));
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    // Le point de départ n'est pas répété.
    expect(draft().points, hasLength(1));
    expect(draft().sources.single.value, GeometrySource.matched);

    await tester.tap(find.byTooltip('Annuler'));
    await settle(tester);
    expect(draft().points, hasLength(drawn));
    expect(asked, hasLength(1));
  });

  testWidgets('le trait suivant part du bout recalé, seul', (tester) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -60));
    asked.single.$2.complete(_result(const [_home, LatLng(45.004, 5)]));
    await settle(tester);

    await draw(tester, const Offset(60, 0));
    expect(asked, hasLength(2));
    expect(asked.last.$1.first.latitude, closeTo(45.004, 1e-9));
    asked.last.$2.complete(
      _result(const [LatLng(45.004, 5), LatLng(45.004, 5.01)]),
    );
    await settle(tester);
    expect(draft().points, hasLength(2));
  });

  testWidgets('sans réseau, on le dit et on peut réessayer', (tester) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -60));
    asked.single.$2.completeError(const MatchTilesUnavailable());
    await settle(tester);
    expect(find.textContaining('Réseau indisponible'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    expect(find.textContaining('Réseau indisponible'), findsNothing);
    expect(asked, hasLength(2));
    asked.last.$2.complete(_result(const [_home, LatLng(45.01, 5)]));
    await settle(tester);
    expect(draft().points, hasLength(1));
    expect(magnet().failed, isEmpty);
  });

  testWidgets('aucune voie : le trait reste, sans Réessayer', (tester) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -60));
    final drawn = draft().points.length;
    asked.single.$2.complete(
      _result(const [_home, LatLng(45.01, 5)], matched: 0),
    );
    await settle(tester);
    expect(find.textContaining('Aucune voie'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    expect(draft().points, hasLength(drawn));
  });

  testWidgets('un trait annulé pendant le calcul ne pulse plus', (
    tester,
  ) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -60));
    expect(magnet().working, hasLength(1));
    container.read(tripHistoryProvider(_trip).notifier).undo();
    await settle(tester);
    expect(magnet().working, isEmpty);
    asked.single.$2.complete(_result(const [_home, LatLng(45.01, 5)]));
    await settle(tester);
    expect(draft().points, isEmpty);
  });

  testWidgets('un résultat attend que le doigt se lève', (tester) async {
    await pumpPencil(tester);
    await draw(tester, const Offset(0, -60));
    final camera = container.read(mapCameraProvider);
    final finger = await tester.startGesture(
      camera.worldToScreen(draft().tip).value,
    );
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(draft().stroke, isNotEmpty);
    asked.first.$2.complete(_result(const [_home, LatLng(45.004, 5)]));
    await settle(tester);
    expect(draft().sources.first.value, GeometrySource.drawn);
    await finger.up();
    await settle(tester);
    expect(draft().sources.first.value, GeometrySource.matched);
    expect(magnet().working, hasLength(1));
  });

  testWidgets('éteint, le tracé est libre', (tester) async {
    await pumpPencil(tester);
    await tester.tap(find.byTooltip(RegExp('Aimant allumé')));
    await settle(tester);
    await draw(tester, const Offset(0, -60));
    expect(asked, isEmpty);
    expect(draft().sources.single.value, GeometrySource.drawn);
  });

  testWidgets('crayon en main, une ligne dit dans quel calque il dessine', (
    tester,
  ) async {
    await pumpPencil(tester);
    final editor = container.read(sketchEditorProvider(_trip).notifier);
    editor.dispatch(const .chooseMobility(MobilityType.bike));
    await settle(tester);
    expect(find.text('Nouveau calque · vélo'), findsOneWidget);
    expect(find.byTooltip('Calques'), findsNothing);

    await draw(tester, const Offset(0, -60));
    expect(find.text('Calque 1 · vélo'), findsOneWidget);

    // Le doigt dessine.
    final camera = container.read(mapCameraProvider);
    final finger = await tester.startGesture(
      camera.worldToScreen(draft().tip).value,
    );
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(find.text('Prolonge Calque 1'), findsOneWidget);
    await finger.up();
    await settle(tester);

    editor.dispatch(const .chooseMobility(MobilityType.train));
    await settle(tester);
    expect(
      find.text('Nouveau calque · train, à la suite de Calque 1'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final pencil = tester.getRect(find.byTooltip('Crayon'));

    // Reposé : les calques reviennent, sans que les outils bougent.
    await tester.tap(find.byTooltip('Crayon'));
    await settle(tester);
    expect(find.byTooltip('Calque 1'), findsOneWidget);
    expect(
      tester.getRect(find.byTooltip('Crayon')).center.dy,
      pencil.center.dy,
    );
  });
}
