import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';

class _Trips extends Mock implements TripRepository {}

void main() {
  test('au retour en ligne, seuls les providers en erreur repartent', () async {
    final health = BackendHealthMonitor(probe: () async => false);
    final container = ProviderContainer(
      observers: [ReloadOnReconnection(health)],
      retry: (_, _) => null, // Riverpod a épuisé ses essais.
    );
    addTearDown(health.dispose);
    addTearDown(container.dispose);

    var failedReads = 0;
    var fineReads = 0;
    final failing = FutureProvider<int>((ref) async {
      if (failedReads++ == 0) throw ConnectionFailure();
      return 1;
    });
    final fine = FutureProvider<int>((ref) async => ++fineReads);

    await expectLater(container.read(failing.future), throwsA(anything));
    await container.read(fine.future);

    await health.reportUnreachable();
    health.reportReachable();

    expect(await container.read(failing.future), 1);
    expect(await container.read(fine.future), 1);
  });

  test(
    '« Réessayer » redemande un voyage dont le chargement a échoué',
    () async {
      final tripId = Id<Trip>('trip-1');
      final trips = _Trips();
      when(
        () => trips.getTripBundle(tripId),
      ).thenAnswer((_) async => Left(ConnectionFailure()));
      final container = ProviderContainer(
        overrides: [tripRepositoryProvider.overrideWithValue(trips)],
      );
      addTearDown(container.dispose);

      for (var i = 0; i < 2; i++) {
        expect(
          await container.read(ensureTripLoadedProvider(tripId).future),
          isA<ConnectionFailure>(),
        );
        await container.pump();
      }
      verify(() => trips.getTripBundle(tripId)).called(2);
    },
  );
}
