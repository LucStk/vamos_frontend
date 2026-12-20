import 'package:discovery_application/src/atlas/application/atlas_repository.dart';
import 'package:discovery_application/src/atlas/domain/atlas_trip_page.dart';
import 'package:discovery_application/src/atlas/domain/territory.dart';
import 'package:discovery_application/src/discovery/application/discovery_cache.dart';
import 'package:discovery_application/src/discovery/domain/discovery_filters.dart';
import 'package:domain_core/domain_core.dart';
import 'package:path_editor/path_editor.dart' show sameItems;

/// Une ligne de la bibliothèque : le voyage, et son rang dans la liste.
///
/// Le rang est la légende : c'est le même nombre sur la carte résumé et sur le
/// tracé de la planche. Les couleurs, elles, viennent de l'identifiant
/// (`tripColor`) et peuvent se répéter — il n'y en a que dix. C'est le nombre
/// qui désambiguïse.
typedef AtlasTripRow = ({int index, VisibleTrip trip});

/// Les lignes de [trips] que montre la fenêtre visible [window] (`last`
/// inclus) : ce sont elles qu'on trace sur la planche.
List<AtlasTripRow> rowsIn(
  List<VisibleTrip> trips,
  ({int first, int last}) window,
) {
  if (window.last < window.first || trips.isEmpty) return const [];
  final first = window.first.clamp(0, trips.length - 1);
  final last = window.last.clamp(0, trips.length - 1);
  return [for (var i = first; i <= last; i++) (index: i, trip: trips[i])];
}

/// La bibliothèque de la sélection courante : ce que la partie basse montre.
final class AtlasLibraryState {
  const AtlasLibraryState({
    this.trips = const [],
    this.totalCount = 0,
    this.hasMore = false,
    this.loading = false,
  });

  final List<VisibleTrip> trips;

  /// Voyages à cette échelle, pas seulement ceux déjà chargés.
  final int totalCount;
  final bool hasMore;
  final bool loading;

  @override
  bool operator ==(Object other) =>
      other is AtlasLibraryState &&
      other.totalCount == totalCount &&
      other.hasMore == hasMore &&
      other.loading == loading &&
      sameItems(other.trips, trips);

  @override
  int get hashCode =>
      Object.hash(totalCount, hasMore, loading, Object.hashAll(trips));
}

/// Charge la bibliothèque de la sélection, page par page.
///
/// Comme `MapDiscovery`, un mixin que l'application monte en lui fournissant
/// ce qu'on regarde ([targets], [filters]). Celui qui le monte appelle
/// [restart] quand la sélection ou les filtres changent : on repart alors de
/// la première page, car le classement du serveur est propre à une
/// sélection, on ne peut pas y recoller les pages d'une autre.
mixin AtlasPaging implements StateWriter<AtlasLibraryState> {
  AtlasRepository get atlasRepo;

  /// Les territoires regardés : la sélection, ou tout le cadre quand rien
  /// n'est sélectionné. null tant qu'il n'y a pas de cadre.
  Set<TerritoryId>? get targets;

  /// Les filtres choisis en ce moment.
  TripDiscoveryFilters get filters;

  /// Faux une fois celui qui le monte parti : une réponse qui arrive alors
  /// est ignorée.
  bool get active;

  /// Une page reçue, dont l'application garde les titres, photos et auteurs.
  void received(AtlasTripPage page);

  /// Signale l'échec d'une demande, que rien n'attend.
  void reportFailure(String what, Failure failure);

  static const pageSize = 20;

  /// Lignes d'avance à charger sous la fenêtre visible, pour que la planche
  /// n'attende jamais pendant un défilement rapide.
  static const lookahead = 6;

  /// Incrémenté à chaque [restart] : les réponses parties sous l'ancienne
  /// sélection ne doivent pas s'ajouter à la nouvelle liste.
  int _generation = 0;
  bool _inFlight = false;

  /// Repart de la première page, et renvoie l'état à montrer d'ici là.
  AtlasLibraryState restart() {
    _generation++;
    final asked = targets;
    if (asked == null) return const AtlasLibraryState();
    final chosen = filters;
    Future.microtask(() => _load(asked, chosen, from: 0));
    return const AtlasLibraryState(loading: true);
  }

  /// Charge la suite si la fenêtre visible approche du bas de ce qui est là.
  void ensureLoadedUpTo(int row) {
    final current = state;
    if (!current.hasMore || _inFlight) return;
    if (row + lookahead < current.trips.length) return;
    final asked = targets;
    if (asked == null) return;
    _load(asked, filters, from: current.trips.length);
  }

  Future<void> _load(
    Set<TerritoryId> targets,
    TripDiscoveryFilters filters, {
    required int from,
  }) async {
    // Pas de garde sur `_inFlight` ici : une nouvelle sélection doit partir
    // même si la page précédente est encore en vol — c'est le compteur de
    // génération qui écarte la réponse périmée. Seule la pagination
    // ([ensureLoadedUpTo]) refuse d'empiler les requêtes, pour ne pas ajouter
    // deux fois la même page.
    if (!active) return;
    final generation = _generation;
    _inFlight = true;
    if (from > 0) {
      state = AtlasLibraryState(
        trips: state.trips,
        totalCount: state.totalCount,
        hasMore: state.hasMore,
        loading: true,
      );
    }

    final result = await atlasRepo.tripsInTerritories(
      targets,
      filters,
      offset: from,
      limit: pageSize,
    );
    _inFlight = false;
    if (!active || generation != _generation) return;

    result.fold(
      (failure) {
        reportFailure('tripsInTerritories', failure);
        state = AtlasLibraryState(
          trips: state.trips,
          totalCount: state.totalCount,
          hasMore: false,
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
        state = AtlasLibraryState(
          trips: from == 0 ? arrived : [...state.trips, ...arrived],
          totalCount: page.totalCount,
          hasMore: page.hasMore,
        );
      },
    );
  }
}
