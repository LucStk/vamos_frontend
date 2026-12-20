import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:discovery_application/src/atlas/domain/stored_territory.dart';
import 'package:discovery_application/src/atlas/domain/territory.dart';
import 'package:discovery_application/src/atlas/domain/territory_atlas.dart';

/// L'arbre lu dans le fichier statique que publie le serveur
/// (`export_territories`), déjà décodé du JSON.
///
/// Les identifiants sont ceux de la base : c'est eux que `tripsInTerritories`
/// attend en retour.
TerritoryAtlas decodeTerritoryFile(Map<String, dynamic> json) =>
    TerritoryAtlas.of(json['version'] as String, [
      for (final t in json['territories'] as List)
        _territory(t as Map<String, dynamic>),
    ]);

StoredTerritory _territory(Map<String, dynamic> json) {
  final bounds = json['bounds'] as Map<String, dynamic>;
  final parentId = json['parentId'] as String?;
  return StoredTerritory(
    id: TerritoryId(json['id'] as String),
    parentId: parentId == null ? null : TerritoryId(parentId),
    name: json['name'] as String,
    level: _level(json['level'] as int),
    bounds: MapLatLngBounds(
      west: (bounds['minLng'] as num).toDouble(),
      south: (bounds['minLat'] as num).toDouble(),
      east: (bounds['maxLng'] as num).toDouble(),
      north: (bounds['maxLat'] as num).toDouble(),
    ),
    colorIndex: json['colorIndex'] as int,
    parts: [
      for (final polygon in json['shape'] as List)
        if ((polygon as List).isNotEmpty)
          // Le premier anneau est le contour, les suivants ses trous.
          (
            outline: _ring(polygon.first as List),
            holes: [for (final hole in polygon.skip(1)) _ring(hole as List)],
          ),
    ],
  );
}

/// Les `admin_level` du serveur.
TerritoryLevel _level(int level) => switch (level) {
  0 => TerritoryLevel.world,
  1 => TerritoryLevel.continent,
  2 => TerritoryLevel.country,
  4 => TerritoryLevel.region,
  6 => TerritoryLevel.subregion,
  8 => TerritoryLevel.locality,
  // Un niveau que ce client ne connaît pas encore : il se dessine et se
  // touche comme les autres, seul son libellé est générique.
  _ => TerritoryLevel.region,
};

/// Un anneau reçu **à plat** — latitude, longitude, latitude… — réassemblé.
List<LatLng> _ring(List flat) => [
  for (var i = 0; i + 1 < flat.length; i += 2)
    LatLng((flat[i] as num).toDouble(), (flat[i + 1] as num).toDouble()),
];
