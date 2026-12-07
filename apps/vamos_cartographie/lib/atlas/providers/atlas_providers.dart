import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/atlas/providers/atlas_repository_provider.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_discovery_provider.dart';
import 'package:vamos_cartographie/domain_features/user_profile/user_profile.dart';

part 'atlas_providers.g.dart';

/// Une ligne de la bibliothèque : le voyage, et son rang dans la liste.
///
/// Le rang est la légende : c'est le même nombre sur la carte résumé et sur le
/// tracé de la planche. Les couleurs, elles, viennent de l'identifiant
/// (`tripColor`) et peuvent se répéter — il n'y en a que dix. C'est le nombre
/// qui désambiguïse.
typedef AtlasTripRow = ({int index, VisibleTrip trip});

/// Le territoire dont on regarde la planche. `null` : le monde, dont on ne
/// connaît pas encore l'identifiant (il arrive avec la première planche).
@Riverpod(keepAlive: true)
class AtlasFrame extends _$AtlasFrame {
  @override
  TerritoryId? build() => null;

  /// Le territoire visé devient le cadre.
  ///
  /// Trois gestes y mènent, et l'effet est le même : toucher un enfant de la
  /// planche (on descend d'une échelle), toucher un voisin (on se déplace
  /// latéralement), ou choisir un résultat de recherche (on vise d'où qu'il
  /// soit).
  void enter(TerritoryId territory) => state = territory;

  /// Remonter d'une échelle.
  ///
  /// Le parent est passé plutôt que lu de [atlasPlateProvider] : c'est la
  /// planche qui observe le cadre, et le lire ici fermerait le cycle. Le
  /// bouton qui remonte l'a de toute façon sous les yeux.
  void up(TerritoryId parent) => state = parent;
}

/// L'arbre entier des territoires, téléchargé une fois par lancement.
///
/// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
/// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
/// garder fait disparaître une requête par navigation — la planche, les
/// ancêtres et le territoire sous le doigt se calculent ici. Il ne reste à
/// demander que les voyages.
///
/// **Il arrive en deux temps**, et c'est pour ça que ce flux émet deux fois :
/// l'ossature — identité, parent, nom, boîte, teinte — pèse quelques centaines
/// de kio et suffit à composer une planche, à remonter les ancêtres et à
/// chercher par nom ; les contours sont cent fois plus lourds et suivent
/// derrière. Mesuré : tout attendre d'un bloc tenait l'Atlas bloqué dix
/// secondes à la première ouverture, pour des formes dont il n'a besoin que
/// pour peindre.
///
/// Un échec des contours laisse l'ossature en place : on navigue sans voir les
/// aplats plutôt que de ne rien voir du tout.
///
/// **En mémoire et non sur disque** : un cache disque demanderait
/// `path_provider` et un format à écrire, et ce qu'il économise — le
/// téléchargement d'un démarrage à froid — se mesure avant de se construire.
/// La version est déjà là pour ça, elle attend son cache.
@Riverpod(keepAlive: true)
Stream<TerritoryAtlas> territoryAtlas(Ref ref) async* {
  final repository = ref.read(atlasRepositoryProvider);

  final ossature = await repository.territoryAtlas();
  final atlas = ossature.fold((failure) => throw failure, (atlas) => atlas);
  yield atlas;

  final contours = await repository.territoryShapes();
  final shapes = contours.fold<TerritoryShapes?>((failure) {
    debugPrint('territoryShapes : $failure');
    return null;
  }, (shapes) => shapes);
  if (shapes != null) yield atlas.withShapes(shapes);
}

/// La planche du cadre courant : son contour, ses enfants, ses ancêtres.
///
/// Composée **en local** depuis l'arbre, donc sans requête : un clic ne coûte
/// plus que la page de voyages. `null` quand aucun territoire n'a été importé,
/// ou que le cadre a disparu d'un réimport — l'Atlas s'affiche vide plutôt
/// qu'en erreur.
///
/// Cadre `null` — la première ouverture, et elle seule — descend aussitôt sur
/// le continent de l'utilisateur : le monde en Mercator ne dit rien à
/// personne. Ça ne coûte plus rien depuis que l'arbre est en main. Le bouton
/// « remonter » passe l'identifiant du monde, pas `null`, donc y revenir à la
/// main n'est pas une première ouverture et n'y redescend pas.
@Riverpod(keepAlive: true)
Future<AtlasPlate?> atlasPlate(Ref ref) async {
  final atlas = await ref.watch(territoryAtlasProvider.future);
  final frame = ref.watch(atlasFrameProvider);
  if (frame != null) return atlas.plate(frame);

  final world = atlas.plate(null);
  if (world == null) return null;
  final home = homeContinent(world, _deviceCountryCode());
  return home == null ? world : atlas.plate(home.id);
}

/// Le pays de l'appareil, ou `null` si aucune de ses locales n'en porte.
///
/// Les locales sont parcourues dans l'ordre des préférences du système :
/// « fr » seul n'a pas de pays, « fr_FR » oui.
String? _deviceCountryCode() {
  for (final locale in PlatformDispatcher.instance.locales) {
    if (locale.countryCode case final code? when code.isNotEmpty) return code;
  }
  return null;
}

/// Les territoires choisis dans le cadre, par le lasso. Vide : tout le cadre.
///
/// Se remet à vide à chaque changement de cadre : une sélection ne survit pas
/// au changement d'échelle, ses territoires n'y existent plus.
@Riverpod(keepAlive: true)
class AtlasSelection extends _$AtlasSelection {
  @override
  Set<TerritoryId> build() {
    ref.watch(atlasFrameProvider);
    return const {};
  }

  void set(Set<TerritoryId> territories) => state = territories;

  void clear() => state = const {};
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
      listEquals(other.trips, trips);

  @override
  int get hashCode =>
      Object.hash(totalCount, hasMore, loading, Object.hashAll(trips));
}

/// Charge la bibliothèque de la sélection, page par page.
///
/// Repart de la première page à chaque changement de sélection ou de filtres :
/// le classement du serveur est propre à une sélection, on ne peut pas y
/// recoller les pages d'une autre.
@Riverpod(keepAlive: true)
class AtlasLibrary extends _$AtlasLibrary {
  static const _pageSize = 20;

  /// Lignes d'avance à charger sous la fenêtre visible, pour que la planche
  /// n'attende jamais pendant un défilement rapide.
  static const _lookahead = 6;

  /// Incrémenté à chaque changement de sélection : les réponses parties sous
  /// l'ancienne ne doivent pas s'ajouter à la nouvelle liste.
  int _generation = 0;
  bool _inFlight = false;

  @override
  AtlasLibraryState build() {
    // Le CADRE et non la planche : `atlasPlateProvider` émet aussi quand il
    // repart en chargement, en gardant sa valeur précédente. S'abonner à lui
    // entier relançait donc la page des mêmes territoires à chaque clic —
    // une requête pour rien, et un aller-retour de l'état de chargement.
    // `Territory` s'égale par identifiant, donc ce `select` ne réveille la
    // bibliothèque que quand on change vraiment de territoire.
    final frame = ref.watch(
      atlasPlateProvider.select((plate) => plate.value?.frame),
    );
    final selection = ref.watch(atlasSelectionProvider);
    // Les mêmes filtres que l'Explorer : ce que l'utilisateur veut voir ne
    // dépend pas de la vue par laquelle il le cherche.
    final filters = ref.watch(tripDiscoveryFiltersProvider);
    _generation++;
    if (frame == null) return const AtlasLibraryState();

    // Rien de sélectionné : c'est tout le cadre qu'on regarde.
    final targets = selection.isEmpty ? {frame.id} : selection;
    Future.microtask(() => _load(targets, filters, from: 0));
    return const AtlasLibraryState(loading: true);
  }

  /// Charge la suite si la fenêtre visible approche du bas de ce qui est là.
  void ensureLoadedUpTo(int row) {
    final current = state;
    if (!current.hasMore || _inFlight) return;
    if (row + _lookahead < current.trips.length) return;

    final plate = ref.read(atlasPlateProvider).value;
    if (plate == null) return;
    final selection = ref.read(atlasSelectionProvider);
    _load(
      selection.isEmpty ? {plate.frame.id} : selection,
      ref.read(tripDiscoveryFiltersProvider),
      from: current.trips.length,
    );
  }

  Future<void> _load(
    Set<TerritoryId> targets,
    TripDiscoveryFilters filters, {
    required int from,
  }) async {
    // Pas de garde sur `_inFlight` ici : une nouvelle sélection doit partir
    // même si la page précédente est encore en vol — c'est le compteur de
    // génération qui écarte la réponse périmée. Seule la pagination
    // (`ensureLoadedUpTo`) refuse d'empiler les requêtes, pour ne pas ajouter
    // deux fois la même page.
    if (!ref.mounted) return;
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

    final result = await ref
        .read(atlasRepositoryProvider)
        .tripsInTerritories(targets, filters, offset: from, limit: _pageSize);
    _inFlight = false;
    if (!ref.mounted || generation != _generation) return;

    result.fold((failure) {
      debugPrint('tripsInTerritories : $failure');
      state = AtlasLibraryState(
        trips: state.trips,
        totalCount: state.totalCount,
        hasMore: false,
      );
    }, (page) {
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
      state = AtlasLibraryState(
        trips: from == 0 ? arrived : [...state.trips, ...arrived],
        totalCount: page.totalCount,
        hasMore: page.hasMore,
      );
    });
  }

  /// Titres, photos et auteurs rejoignent les stores, comme pour la
  /// découverte : les cartes résumé s'affichent sans requête de plus.
  void _ingest(AtlasTripPage page) {
    if (page.trips.isEmpty) return;
    ingestTripSummaries(ref, [for (final t in page.trips) t.summary]);
    var profiles = ref.read(profileStoreProvider);
    for (final t in page.trips) {
      profiles = profiles.insertProfile(t.owner);
    }
    ref.read(profileStoreProvider.notifier).emit(profiles);
  }
}

/// La fenêtre visible de la bibliothèque, poussée par son défilement.
///
/// C'est elle qui décide des tracés dessinés sur la planche : seuls les
/// voyages qu'on voit en bas sont tracés en haut.
@Riverpod(keepAlive: true)
class AtlasVisibleRows extends _$AtlasVisibleRows {
  @override
  ({int first, int last}) build() {
    // Changer de cadre remet la liste en haut.
    ref.watch(atlasFrameProvider);
    return (first: 0, last: -1);
  }

  void set(({int first, int last}) window) {
    if (window == state) return; // quantifié : une fois par cran, pas par pixel
    state = window;
    ref.read(atlasLibraryProvider.notifier).ensureLoadedUpTo(window.last);
  }
}

/// Les voyages à tracer sur la planche, avec leur numéro de légende.
@Riverpod(keepAlive: true)
List<AtlasTripRow> atlasVisibleTrips(Ref ref) {
  final trips = ref.watch(atlasLibraryProvider.select((s) => s.trips));
  final window = ref.watch(atlasVisibleRowsProvider);
  if (window.last < window.first || trips.isEmpty) return const [];

  final first = window.first.clamp(0, trips.length - 1);
  final last = window.last.clamp(0, trips.length - 1);
  return [
    for (var i = first; i <= last; i++) (index: i, trip: trips[i]),
  ];
}
