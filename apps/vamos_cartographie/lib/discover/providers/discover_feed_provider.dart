import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/domain_features/trip_feed/providers/trip_feed_repository_provider.dart';
import 'package:vamos_cartographie/domain_features/user_profile/user_profile.dart';
import 'package:discovery_application/discovery_application.dart';

part 'discover_feed_provider.g.dart';

/// Ce que montre un onglet de la Découverte.
final class DiscoverFeedState {
  const DiscoverFeedState({
    this.trips = const [],
    this.hasMore = false,
    this.loading = false,
    this.failed = false,
  });

  final List<VisibleTrip> trips;
  final bool hasMore;
  final bool loading;

  /// La dernière page n'est pas arrivée : la grille propose de réessayer.
  final bool failed;
}

/// Un onglet de la Découverte, page par page.
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].
@Riverpod(keepAlive: true)
class DiscoverFeed extends _$DiscoverFeed {
  static const _pageSize = 20;

  /// Incrémenté à chaque rechargement : une page partie avant ne doit pas
  /// s'ajouter à la nouvelle liste.
  int _generation = 0;
  bool _inFlight = false;

  @override
  DiscoverFeedState build(TripFeedTab tab) {
    ref.watch(currentUserIdProvider);
    _generation++;
    Future.microtask(() => _load(from: 0));
    return const DiscoverFeedState(loading: true);
  }

  /// Tirer pour rafraîchir : la grille repart de la première page.
  Future<void> refresh() {
    _generation++;
    return _load(from: 0);
  }

  /// Charge la suite quand la grille approche de la fin de ce qui est là.
  /// Pas après un échec : c'est [retry] qui relance, sur demande.
  void loadMore() {
    if (!state.hasMore || state.failed || _inFlight) return;
    _load(from: state.trips.length);
  }

  /// Redemande la page qui n'est pas arrivée.
  void retry() {
    if (_inFlight) return;
    _load(from: state.trips.length);
  }

  Future<void> _load({required int from}) async {
    if (!ref.mounted) return;
    final generation = _generation;
    _inFlight = true;
    state = DiscoverFeedState(
      trips: state.trips,
      hasMore: state.hasMore,
      loading: true,
    );

    final result = await ref
        .read(tripFeedRepositoryProvider)
        .tripFeed(tab, offset: from, limit: _pageSize);
    _inFlight = false;
    if (!ref.mounted || generation != _generation) return;

    result.fold(
      (failure) {
        debugPrint('tripFeed($tab) : $failure');
        state = DiscoverFeedState(
          trips: state.trips,
          hasMore: state.hasMore,
          failed: true,
        );
      },
      (page) {
        _ingest(page);
        final arrived = [
          for (final t in page.trips)
            VisibleTrip(
              id: t.id,
              score: t.score,
              preview: t.preview,
              daysCount: t.daysCount,
              lengthM: t.lengthM,
              mainMobility: t.mainMobility,
            ),
        ];
        state = DiscoverFeedState(
          trips: from == 0 ? arrived : [...state.trips, ...arrived],
          hasMore: page.hasMore,
        );
      },
    );
  }

  /// Titres, photos et auteurs rejoignent les stores, comme pour l'Atlas :
  /// les cartes s'affichent sans requête de plus.
  void _ingest(TripFeedPage page) {
    if (page.trips.isEmpty) return;
    ingestTripSummaries(ref, [for (final t in page.trips) t.summary]);
    var profiles = ref.read(profileStoreProvider);
    for (final t in page.trips) {
      profiles = profiles.insertProfile(t.owner);
    }
    ref.read(profileStoreProvider.notifier).emit(profiles);
  }
}
