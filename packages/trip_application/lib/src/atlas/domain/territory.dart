import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

typedef TerritoryId = Id<Territory>;

/// Échelles de l'Atlas, de la plus large à la plus fine.
///
/// Ce sont les `admin_level` d'OpenStreetMap pour les quatre niveaux du
/// milieu, plus le continent et le monde, qu'OSM ne découpe pas. Les noms
/// français ne valent qu'en France : ailleurs, [region] est un état ou un
/// Land, [subregion] un comté, [locality] une municipalité.
enum TerritoryLevel { world, continent, country, region, subregion, locality }

/// Une planche de l'Atlas, ou l'un de ses morceaux.
///
/// [outline] est le contour à dessiner **pour le rôle que ce territoire joue
/// dans la planche qui l'a renvoyé** : son propre contour quand il est le
/// cadre, un contour simplifié à l'échelle du cadre quand il n'est qu'un de
/// ses enfants. `null` quand il ne se dessine pas : un ancêtre, qui ne sert
/// qu'à remonter, et le monde en cadre, dont les continents couvrent déjà
/// l'écran.
///
/// Un anneau par morceau : une île est un morceau, les trous (une enclave)
/// ne sont pas renvoyés.
final class Territory {
  const Territory({
    required this.id,
    required this.name,
    required this.level,
    required this.parentId,
    required this.bounds,
    required this.outline,
    this.colorIndex,
  });

  final TerritoryId id;
  final String name;
  final TerritoryLevel level;
  final TerritoryId? parentId;
  final MapLatLngBounds bounds;
  final List<List<LatLng>>? outline;

  /// La teinte de ce territoire sur la planche, de 0 à 2 — et au-delà dans un
  /// découpage qui demande plus de trois couleurs. Deux voisins n'ont jamais
  /// la même.
  ///
  /// `null` pour tout ce qui n'est pas un enfant du cadre : le cadre est un
  /// aplat, un ancêtre ne se dessine pas, un voisin est en transparence.
  final int? colorIndex;

  @override
  bool operator ==(Object other) => other is Territory && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Territory($name, ${level.name})';
}

/// Un résultat de la barre de recherche.
///
/// Sans contour : la recherche renvoie vingt lignes, et le contour n'arrive
/// qu'avec la planche, quand le territoire devient le cadre.
final class TerritoryHit {
  const TerritoryHit({
    required this.id,
    required this.name,
    required this.level,
    required this.parentName,
  });

  final TerritoryId id;
  final String name;
  final TerritoryLevel level;

  /// « Ille-et-Vilaine » sous « Rennes » : de quoi distinguer deux homonymes.
  /// `null` pour le monde.
  final String? parentName;

  @override
  bool operator ==(Object other) => other is TerritoryHit && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Ce qu'il faut pour dessiner une planche : son cadre, de quoi affiner, de
/// quoi remonter, de quoi se situer.
final class AtlasPlate {
  const AtlasPlate({
    required this.frame,
    required this.ancestors,
    required this.children,
    this.surroundings = const [],
  });

  final Territory frame;

  /// Du monde jusqu'au parent du cadre. Vide quand le cadre est le monde.
  final List<Territory> ancestors;

  /// Les territoires qu'on peut toucher pour affiner. Vide au dernier niveau.
  final List<Territory> children;

  /// Les territoires du même niveau autour du cadre, du plus grand au plus
  /// petit. Ils ne sont pas à toucher : ils situent le cadre, en transparence.
  final List<Territory> surroundings;

  /// Le cadre d'un niveau au-dessus, ou `null` si on est au monde.
  Territory? get parent => ancestors.isEmpty ? null : ancestors.last;
}
