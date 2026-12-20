import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:discovery_application/src/atlas/domain/atlas_trip_page.dart';
import 'package:discovery_application/src/atlas/domain/territory.dart';
import 'package:discovery_application/src/atlas/domain/territory_atlas.dart';
import 'package:discovery_application/src/discovery/domain/discovery_filters.dart';

abstract class AtlasRepository {
  /// L'arbre entier, contours compris, lu dans le fichier statique que publie
  /// le serveur. De quoi composer une planche, tester le doigt et chercher
  /// par nom sans rien demander de plus.
  ///
  /// Un flux : l'arbre gardé sur l'appareil d'abord, s'il y en a un, puis
  /// celui du serveur s'il a changé depuis.
  Stream<Either<Failure, TerritoryAtlas>> territoryAtlas();

  /// Les voyages à l'échelle de ces territoires. Leur réunion est le cadre.
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset,
    int limit,
  });
}
