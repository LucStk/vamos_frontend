import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';

final _owner = UserProfile(id: UserId('owner'), profileName: 'luc', bio: '');

DiscoveredTrip _trip(String id, LatLng at) => DiscoveredTrip(
  summary: TripSummary(
    trip: Trip(id: TripId(id), ownerId: _owner.id),
    storedFiles: const <StoredFileFields>[],
  ),
  owner: _owner,
  score: 1,
  preview: [
    [at, LatLng(at.latitude + 0.001, at.longitude + 0.001)],
  ],
  daysCount: 1,
  lengthM: 0,
  mainMobility: null,
);

/// Le serveur : un voyage au centre de chaque tuile demandée.
final class _Repo implements DiscoveryRepository {
  final asked = <({int tiles, int perTile})>[];
  Completer<void>? hold;

  @override
  Future<Either<Failure, List<DiscoveryTileResult>>> discoverTrips(
    Iterable<DiscoveryTile> tiles,
    TripDiscoveryFilters filters, {
    int perTile = 12,
  }) async {
    asked.add((tiles: tiles.length, perTile: perTile));
    await hold?.future;
    return Right([
      for (final t in tiles)
        DiscoveryTileResult(
          tile: t,
          trips: [_trip('${t.z}/${t.x}/${t.y}', _center)],
        ),
    ]);
  }
}

// Vue d'environ 10 km autour de Rennes.
const _rennes = MapLatLngBounds(
  north: 48.15,
  south: 48.07,
  east: -1.62,
  west: -1.74,
);
const _center = LatLng(48.11, -1.68);

final class _Discovery with MapDiscovery {
  _Discovery(this.discoveryRepo);

  @override
  final _Repo discoveryRepo;

  @override
  TripDiscoveryState state = const TripDiscoveryState();

  @override
  DiscoveryView? view = (zoom: 13, viewportMaxPx: 1024, bounds: _rennes);

  @override
  TripDiscoveryFilters filters = TripDiscoveryFilters.none;

  @override
  bool active = true;

  final got = <DiscoveryTileResult>[];
  @override
  void received(List<DiscoveryTileResult> tiles) => got.addAll(tiles);

  @override
  void reportFailure(String what, Failure failure) => fail('$what : $failure');
}

void main() {
  late _Repo repo;
  late _Discovery discovery;

  setUp(() {
    repo = _Repo();
    discovery = _Discovery(repo);
  });

  test('une vue demande ses tuiles une fois, puis sort du cache', () async {
    await discovery.refresh();
    expect(repo.asked, hasLength(1));
    expect(repo.asked.single.perTile, 12);
    expect(discovery.state.trips, isNotEmpty);
    expect(discovery.state.loading, isFalse);
    expect(discovery.got, isNotEmpty);

    await discovery.refresh();
    expect(repo.asked, hasLength(1));
  });

  test('pendant la demande, la vue charge', () async {
    repo.hold = Completer();
    final done = discovery.refresh();
    expect(discovery.state.loading, isTrue);
    repo.hold!.complete();
    await done;
    expect(discovery.state.loading, isFalse);
  });

  test('plus de voyages : un palier de plus, tout est redemandé', () async {
    await discovery.refresh();
    discovery.showMore();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(repo.asked.last.perTile, 21);
    expect(repo.asked, hasLength(2));

    discovery.showMore();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(discovery.state.canShowMore, isFalse);
  });

  test('une réponse demandée sous l\'ancien palier est ignorée', () async {
    repo.hold = Completer();
    final first = discovery.refresh();
    discovery.showMore();
    repo.hold!.complete();
    await first;
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    // La réponse de l'ancien palier ne rejoint ni le cache ni l'application.
    expect(repo.asked.map((a) => a.perTile), [12]);
    expect(discovery.got, isEmpty);
    expect(discovery.state.trips, isEmpty);
  });

  test('parti, une réponse ne change plus rien', () async {
    repo.hold = Completer();
    final done = discovery.refresh();
    discovery.active = false;
    repo.hold!.complete();
    await done;
    expect(discovery.got, isEmpty);
  });
}
