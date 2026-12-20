import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/errors/exceptions_mappers/exceptions_mappers.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_mappers.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/territory_file_datasource.dart';
import 'package:discovery_application/discovery_application.dart';

class AtlasRepositoryImpl extends AtlasRepository {
  AtlasRepositoryImpl(this.remote, this.territories);

  final AtlasRemoteDatasource remote;
  final TerritoryFileDatasource territories;

  @override
  Stream<Either<Failure, TerritoryAtlas>> territoryAtlas() async* {
    try {
      await for (final atlas in territories.territoryAtlas()) {
        yield Right(atlas);
      }
    } catch (e, s) {
      yield Left(ExceptionMapper.fromException(e, stackTrace: s));
    }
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
