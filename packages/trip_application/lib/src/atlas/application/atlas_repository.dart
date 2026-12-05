import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/atlas/domain/atlas_trip_page.dart';
import 'package:trip_application/src/atlas/domain/territory.dart';
import 'package:trip_application/src/discovery/domain/discovery_filters.dart';

abstract class AtlasRepository {
  /// La planche de [frame], ou celle du monde si `null`.
  ///
  /// `null` en retour quand le territoire n'existe pas, et quand aucun
  /// territoire n'a été importé : l'Atlas s'affiche alors vide.
  Future<Either<Failure, AtlasPlate?>> plate(TerritoryId? frame);

  /// Les voyages à l'échelle de ces territoires. Leur réunion est le cadre.
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset,
    int limit,
  });
}
