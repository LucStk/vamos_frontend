import 'package:discovery_application/src/discovery/application/discovery_cache.dart';
import 'package:discovery_application/src/discovery/application/discovery_repository.dart';
import 'package:discovery_application/src/discovery/domain/discovered_trip.dart';
import 'package:discovery_application/src/discovery/domain/discovery_filters.dart';
import 'package:discovery_application/src/discovery/domain/discovery_tile.dart';
import 'package:domain_core/domain_core.dart';
import 'package:path_editor/path_editor.dart' show sameItems;

/// Ce que la carte montre : son zoom, son plus grand côté en pixels, et ce
/// qu'elle couvre.
typedef DiscoveryView = ({
  double zoom,
  double viewportMaxPx,
  MapLatLngBounds bounds,
});

/// Voyages à dessiner pour la vue courante.
final class TripDiscoveryState {
  const TripDiscoveryState({
    this.trips = const [],
    this.loading = false,
    this.canShowMore = true,
    this.failed = false,
  });

  final List<VisibleTrip> trips;
  final bool loading;

  /// Reste-t-il un palier de densité à demander ? Faux au dernier palier :
  /// la dernière carte du carrousel ne propose plus rien.
  final bool canShowMore;

  /// La dernière demande a échoué : il manque peut-être des voyages.
  final bool failed;

  @override
  bool operator ==(Object other) =>
      other is TripDiscoveryState &&
      other.loading == loading &&
      other.canShowMore == canShowMore &&
      other.failed == failed &&
      sameItems(other.trips, trips);

  @override
  int get hashCode =>
      Object.hash(loading, canShowMore, failed, Object.hashAll(trips));
}

/// La découverte des voyages sur la carte : à chaque [refresh], calcule les
/// tuiles de la vue, montre aussitôt ce que le cache en sait, et demande au
/// serveur les tuiles manquantes ou périmées (une seule requête pour toutes).
///
/// Comme `SketchEditor`, un mixin que l'application monte en lui fournissant
/// ses dépendances. Il ne suit pas la caméra lui-même : celui qui le monte
/// appelle [refresh] quand le geste s'arrête, et lui dit ce que la carte
/// montre ([view]).
///
/// Le cache vit avec lui : il survit aux changements de filtres et de vue, ce
/// qui permet de réafficher sans requête une zone déjà vue.
mixin MapDiscovery implements StateWriter<TripDiscoveryState> {
  DiscoveryRepository get discoveryRepo;

  /// Ce que la carte montre en ce moment ; null tant qu'elle n'est pas prête.
  DiscoveryView? get view;

  /// Les filtres choisis en ce moment.
  TripDiscoveryFilters get filters;

  /// Faux une fois celui qui le monte parti : une réponse qui arrive alors
  /// est ignorée.
  bool get active;

  /// Les voyages reçus, à verser où l'application les garde (titres, photos,
  /// auteurs).
  void received(List<DiscoveryTileResult> tiles);

  /// Signale l'échec d'une demande, que rien n'attend.
  void reportFailure(String what, Failure failure);

  /// Paliers de densité. `perTile` est ce qu'on demande au serveur (30 est son
  /// plafond), `maxTrips` ce que la vue garde après dédoublonnage des tuiles.
  /// [showMore] monte d'un palier.
  static const steps = [
    (perTile: 12, maxTrips: 40),
    (perTile: 21, maxTrips: 80),
    (perTile: 30, maxTrips: 120),
  ];

  final _cache = TripDiscoveryCache();
  final _inFlight = <(TripDiscoveryFilters, DiscoveryTile)>{};
  int? _level;
  int _step = 0;

  /// Incrémenté à chaque changement de palier : les réponses demandées sous
  /// l'ancien palier sont périmées et ne doivent pas rejoindre le cache.
  int _generation = 0;

  /// Montre la vue, et demande ce qui lui manque.
  Future<void> refresh() async {
    final current = view;
    if (!active || current == null) return;
    final asked = filters;
    _level = DiscoveryTile.levelFor(
      zoom: current.zoom,
      viewportMaxPx: current.viewportMaxPx,
      current: _level,
    );
    final tiles = DiscoveryTile.covering(current.bounds, _level!);
    final missing = _cache
        .missing(asked, tiles, DateTime.now())
        .where((t) => !_inFlight.contains((asked, t)))
        .toList();

    _emit(current, asked, loading: missing.isNotEmpty);
    if (missing.isEmpty) return;

    final keys = [for (final t in missing) (asked, t)];
    _inFlight.addAll(keys);
    final generation = _generation;
    final result = await discoveryRepo.discoverTrips(
      missing,
      asked,
      perTile: steps[_step].perTile,
    );
    _inFlight.removeAll(keys);
    if (!active || generation != _generation) return;

    result.fold((failure) => reportFailure('discoverTrips', failure), (tiles) {
      received(tiles);
      final now = DateTime.now();
      for (final tile in tiles) {
        _cache.put(asked, tile, now);
      }
    });
    // La vue a pu bouger pendant la requête : on recalcule sur la vue
    // actuelle (si les filtres ont changé entre-temps, ce lot est en cache
    // sous les anciens filtres et ne s'affiche pas).
    if (view case final now?) {
      _emit(now, filters, failed: result.isLeft());
    }
  }

  /// Monte d'un palier de densité et redemande la vue : le bouton « plus de
  /// voyages » de la dernière carte du carrousel.
  void showMore() {
    if (_step >= steps.length - 1) return;
    _step++;
    _generation++;
    // La clé du cache ne tient pas compte du palier : ses tuiles ne
    // contiennent que l'ancienne densité, il faut les redemander.
    _cache.clear();
    Future.microtask(refresh);
  }

  void _emit(
    DiscoveryView view,
    TripDiscoveryFilters filters, {
    bool? loading,
    bool failed = false,
  }) {
    final level = _level;
    if (level == null) return;
    state = TripDiscoveryState(
      trips: _cache.visible(
        filters: filters,
        tiles: DiscoveryTile.covering(view.bounds, level),
        viewport: view.bounds,
        maxTrips: steps[_step].maxTrips,
      ),
      loading: loading ?? _inFlight.isNotEmpty,
      canShowMore: _step < steps.length - 1,
      failed: failed,
    );
  }
}
