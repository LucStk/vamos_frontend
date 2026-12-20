import 'package:dartz/dartz.dart';
import 'package:discovery_application/src/discovery/domain/discovered_trip.dart';
import 'package:discovery_application/src/discovery/domain/discovery_filters.dart';
import 'package:discovery_application/src/discovery/domain/discovery_tile.dart';
import 'package:domain_core/domain_core.dart';

/// Les voyages des autres, tels que la carte les découvre.
abstract interface class DiscoveryRepository {
  /// Voyages les plus pertinents de chaque tuile, à l'échelle de la tuile.
  Future<Either<Failure, List<DiscoveryTileResult>>> discoverTrips(
    Iterable<DiscoveryTile> tiles,
    TripDiscoveryFilters filters, {
    int perTile = 12,
  });
}
