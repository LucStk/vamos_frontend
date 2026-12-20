import 'package:dartz/dartz.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_remote_datasource.dart';

/// La découverte des voyages, par la même source que les voyages.
class DiscoveryRepositoryImpl implements DiscoveryRepository {
  DiscoveryRepositoryImpl(this.remote);

  final TripRemoteDatasource remote;

  @override
  Future<Either<Failure, List<DiscoveryTileResult>>> discoverTrips(
    Iterable<DiscoveryTile> tiles,
    TripDiscoveryFilters filters, {
    int perTile = 12,
  }) {
    return guard(() async {
      final data = await remote.discoverTrips(
        tiles: tiles,
        filters: filters,
        perTile: perTile,
      );
      return data.map((tile) => tile.toDomain()).toList();
    });
  }
}
