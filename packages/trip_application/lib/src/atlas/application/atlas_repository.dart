import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/atlas/domain/atlas_trip_page.dart';
import 'package:trip_application/src/atlas/domain/territory.dart';
import 'package:trip_application/src/atlas/domain/territory_atlas.dart';
import 'package:trip_application/src/discovery/domain/discovery_filters.dart';

abstract class AtlasRepository {
  /// L'**ossature** de l'arbre : identité, parent, nom, échelle, boîte,
  /// teinte. De quoi composer une planche et chercher par nom, sans contour.
  ///
  /// [version] est celle déjà détenue : si rien n'a changé, le serveur renvoie
  /// une liste vide et c'est l'arbre en main qui reste valable. L'appelant
  /// reconnaît ce cas à un arbre vide dont la version est la sienne.
  Future<Either<Failure, TerritoryAtlas>> territoryAtlas({String? version});

  /// Les contours de tout l'arbre, à apparier par
  /// [TerritoryAtlas.withShapes]. C'est la requête longue : cent fois le poids
  /// de l'ossature, et l'Atlas s'ouvre sans l'attendre.
  Future<Either<Failure, TerritoryShapes>> territoryShapes();

  /// La planche de [frame], ou celle du monde si `null`.
  ///
  /// `null` en retour quand le territoire n'existe pas, et quand aucun
  /// territoire n'a été importé : l'Atlas s'affiche alors vide.
  Future<Either<Failure, AtlasPlate?>> plate(TerritoryId? frame);

  /// Territoires dont le nom commence par [prefix], du plus large au plus
  /// fin. Un préfixe vide ne part pas en requête.
  Future<Either<Failure, List<TerritoryHit>>> searchTerritories(
    String prefix, {
    int limit,
  });

  /// Les voyages à l'échelle de ces territoires. Leur réunion est le cadre.
  Future<Either<Failure, AtlasTripPage>> tripsInTerritories(
    Iterable<TerritoryId> territories,
    TripDiscoveryFilters filters, {
    int offset,
    int limit,
  });
}
