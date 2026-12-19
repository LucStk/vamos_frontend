import 'package:terrain_elevation/terrain_elevation.dart';

/// D'où l'app tire les altitudes : des tuiles raster d'élévation, lues côté
/// client pour calculer le dénivelé d'un tracé.
///
/// Par défaut, les AWS Terrain Tiles (Terrarium, couverture mondiale, sans
/// clé). Pour d'autres tuiles (MapTiler, Mapbox, ou les nôtres générées avec
/// `rio-rgbify`), dans le fichier `env/` :
///
/// ```
/// ELEVATION_TILES_URL=https://exemple.fr/terrain/{z}/{x}/{y}.png
/// ELEVATION_TILES_ENCODING=terrain-rgb   # ou terrarium
/// ELEVATION_TILES_MAX_ZOOM=13
/// ```
abstract final class ElevationTilesConfig {
  static const _defaultUrl =
      'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png';

  /// Modèle d'adresse, avec `{z}`, `{x}` et `{y}`.
  static String get urlTemplate =>
      _env(const String.fromEnvironment('ELEVATION_TILES_URL')) ?? _defaultUrl;

  static ElevationEncoding get encoding =>
      ElevationEncoding.parse(
        _env(const String.fromEnvironment('ELEVATION_TILES_ENCODING')) ?? '',
      ) ??
      ElevationEncoding.terrarium;

  /// Le zoom le plus fin lu : 13 (~13 m par pixel en France) suffit aux
  /// modèles de terrain à 25-30 m ; un long tracé descend plus bas.
  static int get maxZoom =>
      int.tryParse(
        _env(const String.fromEnvironment('ELEVATION_TILES_MAX_ZOOM')) ?? '',
      ) ??
      13;

  static String? _env(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
