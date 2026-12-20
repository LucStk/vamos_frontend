import 'package:discovery_application/src/discovery/application/discovery_cache.dart';
import 'package:discovery_application/src/feed/feed.dart';
import 'package:domain_core/domain_core.dart';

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
/// Comme `MapDiscovery`, un mixin que l'application monte en lui fournissant
/// l'onglet ([tab]) et le dépôt. Celui qui le monte appelle [restart] quand
/// ce que l'onglet montre change (« Pour moi » et « Abonnements » dépendent
/// de qui regarde).
mixin FeedPaging implements StateWriter<DiscoverFeedState> {
  TripFeedRepository get feedRepo;

  TripFeedTab get tab;

  /// Faux une fois celui qui le monte parti : une réponse qui arrive alors
  /// est ignorée.
  bool get active;

  /// Une page reçue, dont l'application garde les titres, photos et auteurs.
  void received(TripFeedPage page);

  /// Signale l'échec d'une demande ; la grille, elle, propose de réessayer.
  void reportFailure(String what, Failure failure);

  static const pageSize = 20;

  /// Incrémenté à chaque rechargement : une page partie avant ne doit pas
  /// s'ajouter à la nouvelle liste.
  int _generation = 0;
  bool _inFlight = false;

  /// Repart de la première page, et renvoie l'état à montrer d'ici là.
  DiscoverFeedState restart() {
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
    if (!active) return;
    final generation = _generation;
    _inFlight = true;
    state = DiscoverFeedState(
      trips: state.trips,
      hasMore: state.hasMore,
      loading: true,
    );

    final result = await feedRepo.tripFeed(tab, offset: from, limit: pageSize);
    _inFlight = false;
    if (!active || generation != _generation) return;

    result.fold(
      (failure) {
        reportFailure('tripFeed($tab)', failure);
        state = DiscoverFeedState(
          trips: state.trips,
          hasMore: state.hasMore,
          failed: true,
        );
      },
      (page) {
        if (page.trips.isNotEmpty) received(page);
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
}
