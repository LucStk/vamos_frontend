import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_mappers.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_file_datasource.dart';

class AtlasRepositoryImpl extends AtlasRepository {
  AtlasRepositoryImpl(this.remote, this.territories);

  final AtlasRemoteDatasource remote;
  final TerritoryFileDatasource territories;

  @override
  Future<Either<Failure, TerritoryAtlas>> territoryAtlas() {
    return guard(territories.territoryAtlas);
  }

  @override
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset = 0,
    int limit = 20,
  }) {
    return guard(() async {
      final data = await remote.tripsInTerritories(
        territories: territories,
        filters: filters,
        offset: offset,
        limit: limit,
      );
      return data.toDomain();
    });
  }
}
