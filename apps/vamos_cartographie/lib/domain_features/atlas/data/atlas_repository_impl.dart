import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_mappers.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/atlas_remote_datasource.dart';

class AtlasRepositoryImpl extends AtlasRepository {
  AtlasRepositoryImpl(this.remote);

  final AtlasRemoteDatasource remote;

  @override
  Future<Either<Failure, TerritoryAtlas>> territoryAtlas({String? version}) {
    return guard(() async {
      final data = await remote.territoryAtlas(version: version);
      return data.toDomain();
    });
  }

  @override
  Future<Either<Failure, TerritoryShapes>> territoryShapes() {
    return guard(() async {
      final data = await remote.territoryShapes();
      return data.toDomain();
    });
  }

  @override
  Future<Either<Failure, AtlasPlate?>> plate(TerritoryId? frame) {
    return guard(() async {
      final data = await remote.plate(frame);
      return data?.toDomain();
    });
  }

  @override
  Future<Either<Failure, List<TerritoryHit>>> searchTerritories(
    String prefix, {
    int limit = 20,
  }) {
    if (prefix.trim().isEmpty) return Future.value(const Right([]));
    return guard(() async {
      final data = await remote.searchTerritories(
        prefix: prefix.trim(),
        limit: limit,
      );
      return [for (final hit in data) hit.toDomain()];
    });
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
