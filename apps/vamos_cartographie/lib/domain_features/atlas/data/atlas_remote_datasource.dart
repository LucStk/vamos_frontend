import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/network/network.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';
import 'package:discovery_application/discovery_application.dart';

/// Datasource distant de l'Atlas : les voyages seulement, les territoires
/// arrivent par [TerritoryFileDatasource]. Renvoie des types GQL bruts : c'est
/// le repository qui les convertit.
class AtlasRemoteDatasource {
  AtlasRemoteDatasource(this.ferryClient);

  final Client ferryClient;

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
