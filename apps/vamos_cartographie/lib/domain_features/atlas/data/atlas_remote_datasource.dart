import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/network/network.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';

/// Datasource distant de l'Atlas. Renvoie des types GQL bruts : c'est le
/// repository qui les convertit.
class AtlasRemoteDatasource {
  AtlasRemoteDatasource(this.ferryClient);

  final Client ferryClient;

  /// L'ossature de l'arbre : sans contour, donc courte.
  ///
  /// Réseau seulement : le conditionnel se fait sur [version], et une réponse
  /// vide veut dire « rien n'a changé ». Passer par le cache de Ferry serait
  /// garder l'arbre en double de celui qui est déjà en mémoire.
  Future<GTerritoryAtlasData_territoryAtlas> territoryAtlas({
    String? version,
  }) async {
    final data = await ferryClient.execute(
      GTerritoryAtlasReq(
        vars: GTerritoryAtlasVars(version: Value.present(version)),
        fetchPolicy: FetchPolicy.NetworkOnly,
      ),
    );
    return data.territoryAtlas;
  }

  /// Les contours de tout l'arbre.
  Future<GTerritoryShapesData_territoryShapes> territoryShapes() async {
    final data = await ferryClient.execute(
      GTerritoryShapesReq(fetchPolicy: FetchPolicy.NetworkOnly),
      // Quinze secondes suffisent à une requête d'écran, pas à quelques
      // mégaoctets de contours. Elle ne part qu'une fois par lancement, et
      // rien n'attend dessus — la planche se repeint à son arrivée.
      timeout: const Duration(seconds: 60),
    );
    return data.territoryShapes;
  }

  /// La planche d'un territoire, ou celle du monde si [frame] est `null`.
  ///
  /// **Cache d'abord**, et il faut le demander : la politique par défaut du
  /// client est `NetworkOnly`, donc une planche déjà vue repartait en requête.
  /// Remonter d'un niveau coûtait un aller-retour complet pour des contours
  /// qu'on avait déjà — et ils ne changent qu'à un réimport.
  ///
  /// La contrepartie est assumée : un réimport n'est pas vu avant un
  /// redémarrage de l'application.
  Future<GAtlasPlateData_atlasPlate?> plate(TerritoryId? frame) async {
    final data = await ferryClient.execute(
      GAtlasPlateReq(
        vars: GAtlasPlateVars(frame: Value.present(frame?.value)),
        fetchPolicy: FetchPolicy.CacheFirst,
      ),
    );
    return data.atlasPlate;
  }

  /// Territoires dont le nom commence par [prefix].
  ///
  /// Cache d'abord, pour la même raison : retaper un préfixe déjà vu — ce que
  /// fait tout effacement de caractère — ne doit pas repartir en requête.
  Future<List<GSearchTerritoriesData_searchTerritories>> searchTerritories({
    required String prefix,
    required int limit,
  }) async {
    final data = await ferryClient.execute(
      GSearchTerritoriesReq(
        vars: GSearchTerritoriesVars(prefix: prefix, limit: limit),
        fetchPolicy: FetchPolicy.CacheFirst,
      ),
    );
    return data.searchTerritories.toList();
  }

  /// Une page de la bibliothèque. Toujours réseau : le classement dépend des
  /// voyages publiés, pas des contours.
  Future<GTripsInTerritoriesData_tripsInTerritories> tripsInTerritories({
    required Iterable<TerritoryId> territories,
    required TripDiscoveryFilters filters,
    required int offset,
    required int limit,
  }) async {
    final data = await ferryClient.execute(
      GTripsInTerritoriesReq(
        fetchPolicy: FetchPolicy.NetworkOnly,
        vars: GTripsInTerritoriesVars(
          territories: [for (final t in territories) t.value],
          filters: Value.present(filters.toGQL()),
          offset: offset,
          limit: limit,
        ),
      ),
    );
    return data.tripsInTerritories;
  }
}
