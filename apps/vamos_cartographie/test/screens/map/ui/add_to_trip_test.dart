import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart' hide Overlay;
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/auth_providers.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';

final _me = UserId('me');

class _Trips extends Fake implements TripRepository {
  @override
  Future<Either<Failure, List<TripSummary>>> getMeTripsSummary() async =>
      Right([
        for (final title in ['Écosse', 'Alpes', ''])
          TripSummary(
            trip: Trip(id: TripId('id-$title'), ownerId: _me, title: title),
            storedFiles: const [],
          ),
      ]);
}

class _Pins extends Fake implements PinRepository {
  final created = <(TripId, PinPlace, String)>[];
  Failure? failure;

  @override
  Future<Either<Failure, PinRemoteModel>> createPin({
    required TripId tripId,
    required PinPlace place,
    String title = '',
  }) async {
    created.add((tripId, place, title));
    if (failure case final failure?) return Left(failure);
    return Right(
      PinRemoteModel(id: PinId('p'), position: place.position, title: title),
    );
  }
}

void main() {
  late _Pins pins;
  late ProviderContainer container;
  const here = LatLng(48, -4);

  /// L'explorateur, le menu ouvert sur le pin de « Brest ».
  Future<void> show(WidgetTester tester, {UserId? user}) async {
    pins = _Pins();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        currentUserIdProvider.overrideWithValue(user),
        tripRepositoryProvider.overrideWithValue(_Trips()),
        pinRepositoryProvider.overrideWithValue(pins),
      ],
    );
    addTearDown(container.dispose);
    final camera = container.read(mapCameraProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Stack(
            children: [
              FlutterMap(
                mapController: camera.mapController,
                options: MapOptions(
                  onMapReady: camera.markReady,
                  initialCenter: here,
                  initialZoom: 10,
                ),
                children: const [],
              ),
              const ExploreMenu(),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final at = camera.latLngToWorldOffset(here);
    final machine = container.read(appModeMachineProvider.notifier);
    machine.apply(
      Transition.set(
        searchResultMarkerSlot,
        SearchResultMarker(point: at, name: 'Brest'),
      ),
    );
    machine.apply(
      Transition.overlay(
        TapMenu(HitObject(object: const MapSearchResult(), point: at)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('choisir un voyage y pose le lieu, sans l\'ouvrir', (
    tester,
  ) async {
    await show(tester, user: _me);
    expect(find.text('Alpes'), findsNothing);
    await tester.tap(find.text('Ajouter à un voyage'));
    await tester.pumpAndSettle();

    // Dans l'ordre du serveur.
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Écosse'), lessThan(top('Alpes')));
    expect(top('Alpes'), lessThan(top('Voyage sans titre')));

    await tester.tap(find.text('Alpes'));
    // La notification se montre en deux temps.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    final (trip, place, title) = pins.created.single;
    expect(trip, TripId('id-Alpes'));
    expect(place.position.latitude, closeTo(48, 1e-6));
    expect(place.position.longitude, closeTo(-4, 1e-6));
    expect(title, 'Brest');

    expect(container.read(mapModeProvider), isA<ExploreMode>());
    expect(container.read(modeOverlayProvider), isNull);
    expect(
      container.read(notificationQueueProvider)?.message,
      'Ajouté à « Alpes »',
    );
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('refusé par le serveur : rien ne dit qu\'il est ajouté', (
    tester,
  ) async {
    await show(tester, user: _me);
    pins.failure = ServerFailure('non');
    await tester.tap(find.text('Ajouter à un voyage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écosse'));
    await tester.pumpAndSettle();
    expect(pins.created, hasLength(1));
    expect(container.read(notificationQueueProvider), isNull);
  });

  testWidgets('sans compte, il propose de se connecter', (tester) async {
    await show(tester);
    await tester.tap(find.text('Ajouter à un voyage'));
    await tester.pumpAndSettle();
    expect(find.text('Un compte est nécessaire'), findsOneWidget);
    expect(find.text('Alpes'), findsNothing);
  });
}
