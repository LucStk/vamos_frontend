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

  /// La planche d'un territoire, ou celle du monde si [frame] est `null`.
  ///
  /// Mise en cache par Ferry : les contours ne changent qu'à un réimport, et
  /// remonter d'un niveau doit être instantané.
  Future<GAtlasPlateData_atlasPlate?> plate(TerritoryId? frame) async {
    final data = await ferryClient.execute(
      GAtlasPlateReq(vars: GAtlasPlateVars(frame: Value.present(frame?.value))),
    );
    return data.atlasPlate;
  }

  /// Territoires dont le nom commence par [prefix].
  ///
  /// Mise en cache par Ferry : retaper un préfixe déjà vu ne repart pas en
  /// requête, et les contours ne changent qu'à un réimport.
  Future<List<GSearchTerritoriesData_searchTerritories>> searchTerritories({
    required String prefix,
    required int limit,
  }) async {
    final data = await ferryClient.execute(
      GSearchTerritoriesReq(
        vars: GSearchTerritoriesVars(prefix: prefix, limit: limit),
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
