import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:tile_analysis/src/geo/tile_math.dart';
import 'package:tile_analysis/src/elevation/elevation_encoding.dart';
import 'package:tile_analysis/src/elevation/elevation_grid.dart';
import 'package:tile_analysis/src/elevation/elevation_profile.dart';

/// Tout ce qu'il faut pour calculer le profil d'un tracé : de simples
/// données, à passer telles quelles à un isolate (`Isolate.run`, `compute`).
class ElevationJob {
  const ElevationJob({
    required this.points,
    required this.zoom,
    required this.tiles,
    this.encoding = ElevationEncoding.terrarium,
    this.stepM = 25,
    this.smoothingM = 100,
    this.thresholdM = 2,
  });

  /// Le tracé.
  final List<LatLng> points;

  /// Le zoom des tuiles de [tiles] (voir [elevationZoomFor]).
  final int zoom;

  /// Les tuiles de [elevationTilesFor], telles que servies (PNG). Une tuile
  /// absente (réseau, hors ligne) laisse un trou, comblé entre ses voisins.
  final Map<TileId, Uint8List> tiles;

  final ElevationEncoding encoding;

  /// Écart entre deux altitudes lues le long du tracé, en mètres.
  final double stepM;

  /// Largeur de la moyenne glissante appliquée au profil avant de cumuler le
  /// dénivelé, en mètres : sans elle, le bruit du relief le gonfle.
  final double smoothingM;

  /// Écart d'altitude en deçà duquel un aller-retour ne compte pas dans le
  /// dénivelé (hystérésis), en mètres.
  final double thresholdM;
}

/// Le zoom le plus fin, au plus [maxZoom], où [points] tient en au plus
/// [maxTiles] tuiles ; jamais sous [minZoom].
///
/// Au zoom 13, un pixel fait ~13 m en France : plus fin que les modèles de
/// terrain (25 à 30 m) dont sont tirées la plupart des tuiles. Un long trajet
/// descend d'un zoom (4 fois moins de tuiles) tant qu'il en demande trop.
int elevationZoomFor(
  List<LatLng> points, {
  int maxZoom = 13,
  int minZoom = 9,
  int maxTiles = 64,
}) {
  var z = maxZoom;
  while (z > minZoom && tilesCovering(points, 0, z: z).length > maxTiles) {
    z--;
  }
  return z;
}

/// Les tuiles au zoom [zoom] à charger pour lire l'altitude le long de
/// [points].
Set<TileId> elevationTilesFor(List<LatLng> points, int zoom) =>
    tilesCovering(points, 0, z: zoom);

/// Calcule le profil de [job]. Synchrone et sans état partagé : à lancer
/// dans un isolate pour ne pas figer l'interface (décoder les PNG coûte).
///
/// Null si le tracé fait moins de deux points ou si aucune altitude n'a pu
/// être lue (aucune tuile).
ElevationProfileResult? runElevationJob(ElevationJob job) {
  if (job.points.length < 2) return null;
  final grids = <TileId, ElevationGrid?>{};
  ElevationGrid? gridOf(TileId t) => grids.putIfAbsent(t, () {
    final bytes = job.tiles[t];
    if (bytes == null || bytes.isEmpty) return null;
    try {
      return decodeElevationGrid(bytes, job.encoding);
    } on Object {
      // Tuile illisible (tronquée) : un trou de plus.
      return null;
    }
  });

  double readElevation(LatLng p) {
    final f = tileXY(p, job.zoom);
    final t = tileOf(p, job.zoom);
    final grid = gridOf(t);
    if (grid == null) return double.nan;
    return grid.sample((f.x - t.x) * grid.width, (f.y - t.y) * grid.height);
  }

  return elevationProfileOf(
    job.points,
    readElevation,
    stepM: job.stepM,
    smoothingM: job.smoothingM,
    thresholdM: job.thresholdM,
  );
}
