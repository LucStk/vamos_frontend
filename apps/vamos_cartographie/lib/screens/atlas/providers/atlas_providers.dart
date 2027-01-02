import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/data/discovery/atlas/providers/atlas_repository_provider.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/account/user_profile/user_profile.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';

part 'atlas_providers.g.dart';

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

/// L'arbre entier des territoires, gardé sur l'appareil d'un lancement à
/// l'autre.
///
/// Mesuré sur les contours réellement stockés, une région pèse une quarantaine
/// de points : les 4 600 régions du monde tiennent en trois mégaoctets. Tout
/// garder fait disparaître une requête par navigation — la planche, les
/// ancêtres, le territoire sous le doigt et la recherche par nom se calculent
/// ici. Il ne reste à demander que les voyages.
///
/// **Un fichier statique et non une requête** : le serveur le publie à chaque
/// import (`just territories-export`), contours compris. Il n'y a plus rien à
/// calculer côté serveur, donc plus de raison de couper l'ossature des
/// contours comme du temps de la requête GraphQL.
///
/// **Un flux** : l'arbre du cache sort tout de suite au lancement, puis
/// celui du serveur le remplace s'il a changé (voir
/// `TerritoryFileDatasource`). Les planches et la recherche suivent.
@Riverpod(keepAlive: true)
Stream<TerritoryAtlas> territoryAtlas(Ref ref) {
  return ref
      .read(atlasRepositoryProvider)
      .territoryAtlas()
      .map((result) => result.fold((failure) => throw failure, (a) => a));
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

/// Ce qu'on veut voir dans l'Atlas : mobilité principale, durée, distance.
///
/// Propres à l'Atlas, le seul endroit où on les règle : appliqués aussi à
/// l'Explorer, ils y cacheraient des voyages sans que rien ne le dise.
@Riverpod(keepAlive: true)
class AtlasFilters extends _$AtlasFilters {
  @override
  TripDiscoveryFilters build() => TripDiscoveryFilters.none;

  void set(TripDiscoveryFilters filters) => state = filters;
}

/// Charge la bibliothèque de la sélection, page par page : la logique est
/// dans `AtlasPaging` (discovery_application).
@Riverpod(keepAlive: true)
class AtlasLibrary extends _$AtlasLibrary with AtlasPaging {
  /// Une page n'est pas arrivée : tout est redemandé au retour en ligne.
  bool _missed = false;

  @override
  AtlasLibraryState build() {
    // Le CADRE et non la planche : `atlasPlateProvider` émet aussi quand il
    // repart en chargement, en gardant sa valeur précédente. S'abonner à lui
    // entier relançait donc la page des mêmes territoires à chaque clic —
    // une requête pour rien, et un aller-retour de l'état de chargement.
    // `Territory` s'égale par identifiant, donc ce `select` ne réveille la
    // bibliothèque que quand on change vraiment de territoire.
    ref.watch(atlasPlateProvider.select((plate) => plate.value?.frame));
    ref.watch(atlasSelectionProvider);
    ref.watch(atlasFiltersProvider);
    _missed = false;
    ref.listen(reconnectionsProvider, (_, _) {
      if (_missed) ref.invalidateSelf();
    });
    return restart();
  }

  @override
  AtlasRepository get atlasRepo => ref.read(atlasRepositoryProvider);

  /// Rien de sélectionné : c'est tout le cadre qu'on regarde.
  @override
  Set<TerritoryId>? get targets {
    final frame = ref.read(atlasPlateProvider).value?.frame;
    if (frame == null) return null;
    final selection = ref.read(atlasSelectionProvider);
    return selection.isEmpty ? {frame.id} : selection;
  }

  @override
  TripDiscoveryFilters get filters => ref.read(atlasFiltersProvider);

  @override
  bool get active => ref.mounted;

  @override
  void reportFailure(String what, Failure failure) {
    _missed = true;
    debugPrint('$what : $failure');
  }

  /// Titres, photos et auteurs rejoignent les stores, comme pour la
  /// découverte : les cartes résumé s'affichent sans requête de plus.
  @override
  void received(AtlasTripPage page) {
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
    // Changer de cadre remet la liste en haut. Le territoire, comme pour la
    // bibliothèque, et non l'identifiant demandé : toucher le cadre de la
    // première ouverture (`null`) le nomme sans en changer, et la liste, qui
    // ne bouge pas, ne redirait pas sa fenêtre — plus aucun tracé.
    ref.watch(atlasPlateProvider.select((plate) => plate.value?.frame));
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
  return rowsIn(trips, ref.watch(atlasVisibleRowsProvider));
}
