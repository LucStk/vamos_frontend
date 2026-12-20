import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';

final _owner = UserProfile(id: UserId('owner'), profileName: 'luc', bio: '');

DiscoveredTrip _trip(int i) => DiscoveredTrip(
  summary: TripSummary(
    trip: Trip(id: TripId('t$i'), ownerId: _owner.id),
    storedFiles: const <StoredFileFields>[],
  ),
  owner: _owner,
  score: 1,
  preview: const [],
  daysCount: 1,
  lengthM: 0,
  mainMobility: null,
);

List<DiscoveredTrip> _page(int from, int count) => [
  for (var i = from; i < from + count; i++) _trip(i),
];

/// Laisse passer les microtâches et la réponse du dépôt.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

final class _AtlasRepo implements AtlasRepository {
  final offsets = <int>[];
  Completer<void>? hold;
  bool failing = false;
  int total = 50;

  @override
  Stream<Either<Failure, TerritoryAtlas>> territoryAtlas() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset = 0,
    int limit = 20,
  }) async {
    offsets.add(offset);
    await hold?.future;
    if (failing) return Left(UnexpectedFailure());
    final count = (total - offset).clamp(0, limit);
    return Right(
      AtlasTripPage(
        trips: _page(offset, count),
        totalCount: total,
        hasMore: offset + count < total,
      ),
    );
  }
}

final class _Atlas with AtlasPaging {
  _Atlas(this.atlasRepo);

  @override
  final _AtlasRepo atlasRepo;

  @override
  AtlasLibraryState state = const AtlasLibraryState();

  @override
  Set<TerritoryId>? targets = {TerritoryId('fr')};

  @override
  TripDiscoveryFilters filters = TripDiscoveryFilters.none;

  @override
  bool active = true;

  int pages = 0;
  @override
  void received(AtlasTripPage page) => pages++;

  int failures = 0;
  @override
  void reportFailure(String what, Failure failure) => failures++;

  Future<void> open() async {
    state = restart();
    await _settle();
  }
}

final class _FeedRepo implements TripFeedRepository {
  final offsets = <int>[];
  bool failing = false;

  @override
  Future<Either<Failure, TripFeedPage>> tripFeed(
    TripFeedTab tab, {
    int offset = 0,
    int limit = 20,
  }) async {
    offsets.add(offset);
    if (failing) return Left(UnexpectedFailure());
    return Right(TripFeedPage(trips: _page(offset, limit), hasMore: true));
  }
}

final class _Feed with FeedPaging {
  _Feed(this.feedRepo);

  @override
  final _FeedRepo feedRepo;

  @override
  DiscoverFeedState state = const DiscoverFeedState();

  @override
  TripFeedTab get tab => TripFeedTab.latest;

  @override
  bool active = true;

  @override
  void received(TripFeedPage page) {}

  @override
  void reportFailure(String what, Failure failure) {}
}

void main() {
  group('AtlasPaging', () {
    late _AtlasRepo repo;
    late _Atlas atlas;

    setUp(() {
      repo = _AtlasRepo();
      atlas = _Atlas(repo);
    });

    test('sans cadre, rien à charger', () async {
      atlas.targets = null;
      await atlas.open();
      expect(atlas.state, const AtlasLibraryState());
      expect(repo.offsets, isEmpty);
    });

    test(
      'la première page, puis la suite quand la fenêtre approche du bas',
      () async {
        await atlas.open();
        expect(atlas.state.trips, hasLength(20));
        expect(atlas.state.totalCount, 50);
        expect(atlas.state.hasMore, isTrue);
        expect(atlas.pages, 1);

        // Loin du bas : rien.
        atlas.ensureLoadedUpTo(20 - AtlasPaging.lookahead - 1);
        await _settle();
        expect(repo.offsets, [0]);

        atlas.ensureLoadedUpTo(20 - AtlasPaging.lookahead);
        await _settle();
        expect(repo.offsets, [0, 20]);
        expect(atlas.state.trips, hasLength(40));
      },
    );

    test('une page en vol n\'est pas redemandée', () async {
      await atlas.open();
      repo.hold = Completer();
      atlas.ensureLoadedUpTo(19);
      atlas.ensureLoadedUpTo(19);
      expect(atlas.state.loading, isTrue);
      repo.hold!.complete();
      await _settle();
      expect(repo.offsets, [0, 20]);
    });

    test('la page d\'une ancienne sélection est écartée', () async {
      repo.hold = Completer();
      atlas.state = atlas.restart();
      await _settle();
      atlas.targets = {TerritoryId('bzh')};
      atlas.state = atlas.restart();
      repo.hold!.complete();
      await _settle();
      await _settle();
      expect(repo.offsets, [0, 0]);
      expect(atlas.pages, 1);
      expect(atlas.state.trips, hasLength(20));
    });

    test('un échec arrête la pagination', () async {
      repo.failing = true;
      await atlas.open();
      expect(atlas.failures, 1);
      expect(atlas.state.hasMore, isFalse);
      expect(atlas.state.loading, isFalse);
    });
  });

  group('FeedPaging', () {
    late _FeedRepo repo;
    late _Feed feed;

    setUp(() {
      repo = _FeedRepo();
      feed = _Feed(repo);
    });

    test('après un échec, seule une nouvelle tentative relance', () async {
      feed.state = feed.restart();
      await _settle();
      expect(feed.state.trips, hasLength(20));

      repo.failing = true;
      feed.loadMore();
      await _settle();
      expect(feed.state.failed, isTrue);
      expect(feed.state.trips, hasLength(20));

      repo.failing = false;
      feed.loadMore();
      await _settle();
      expect(repo.offsets, [0, 20]);

      feed.retry();
      await _settle();
      expect(repo.offsets, [0, 20, 20]);
      expect(feed.state.failed, isFalse);
      expect(feed.state.trips, hasLength(40));
    });

    test('rafraîchir repart de la première page', () async {
      feed.state = feed.restart();
      await _settle();
      feed.loadMore();
      await _settle();
      await feed.refresh();
      expect(repo.offsets, [0, 20, 0]);
      expect(feed.state.trips, hasLength(20));
    });
  });
}
