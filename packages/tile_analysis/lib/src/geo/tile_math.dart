import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Une tuile Web Mercator (schéma XYZ, y vers le sud).
class TileId {
  const TileId(this.z, this.x, this.y);

  final int z;
  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is TileId && other.z == z && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(z, x, y);

  @override
  String toString() => 'TileId($z/$x/$y)';
}

/// Le zoom des tuiles qu'on décode : le plus détaillé d'OpenMapTiles, le seul
/// où figurent tous les chemins et tous les attributs.
const kMatchTileZoom = 14;

/// Position fractionnaire d'un point dans la grille des tuiles au zoom [z].
({double x, double y}) tileXY(LatLng p, int z) {
  final n = math.pow(2, z).toDouble();
  final lat = p.latitude.clamp(-85.05112878, 85.05112878) * math.pi / 180;
  final x = (p.longitude + 180) / 360 * n;
  final y = (1 - _asinh(math.tan(lat)) / math.pi) / 2 * n;
  return (x: x, y: y);
}

/// La tuile qui contient [p] au zoom [z].
TileId tileOf(LatLng p, int z) {
  final t = tileXY(p, z);
  final n = 1 << z;
  return TileId(z, t.x.floor().clamp(0, n - 1), t.y.floor().clamp(0, n - 1));
}

/// Le point d'une tuile en coordonnées internes ([px], [py] entre 0 et
/// [extent], y vers le bas, comme dans une tuile vectorielle).
LatLng tilePointToLatLng(TileId t, double px, double py, int extent) {
  final n = math.pow(2, t.z).toDouble();
  final x = t.x + px / extent;
  final y = t.y + py / extent;
  final lon = x / n * 360 - 180;
  final lat = math.atan(_sinh(math.pi * (1 - 2 * y / n))) * 180 / math.pi;
  return LatLng(lat, lon);
}

/// Mètres par pixel à l'écran (tuiles de 256 px) au zoom [zoom], à la
/// latitude [latitude].
double metersPerPixel(double zoom, double latitude) =>
    156543.03392 *
    math.cos(latitude * math.pi / 180) /
    math.pow(2, zoom).toDouble();

/// Les tuiles z14 à charger pour couvrir [points], élargis de [radius]
/// mètres de chaque côté.
Set<TileId> tilesCovering(
  List<LatLng> points,
  double radius, {
  int z = kMatchTileZoom,
}) {
  final tiles = <TileId>{};
  if (points.isEmpty) return tiles;
  // Une tuile z14 fait au moins ~600 m de côté jusqu'à 75° de latitude :
  // un point tous les ~200 m suffit pour n'en manquer aucune.
  const step = 200.0;
  final dense = _densify(points, step);
  final n = 1 << z;
  for (final p in dense) {
    final dLat = radius / 111320.0;
    final cosLat = math.cos(p.latitude * math.pi / 180).abs();
    final dLon = radius / (111320.0 * math.max(cosLat, 1e-6));
    final a = tileXY(LatLng(p.latitude + dLat, p.longitude - dLon), z);
    final b = tileXY(LatLng(p.latitude - dLat, p.longitude + dLon), z);
    final x0 = a.x.floor().clamp(0, n - 1);
    final x1 = b.x.floor().clamp(0, n - 1);
    final y0 = a.y.floor().clamp(0, n - 1);
    final y1 = b.y.floor().clamp(0, n - 1);
    for (var x = x0; x <= x1; x++) {
      for (var y = y0; y <= y1; y++) {
        tiles.add(TileId(z, x, y));
      }
    }
  }
  return tiles;
}

/// Les points de [points], complétés pour qu'aucun écart ne dépasse [step]
/// mètres (à peu près).
List<LatLng> _densify(List<LatLng> points, double step) {
  const distance = Distance();
  final out = <LatLng>[points.first];
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final d = distance.as(LengthUnit.Meter, a, b);
    final parts = (d / step).ceil();
    for (var k = 1; k <= parts; k++) {
      final t = k / parts;
      out.add(
        LatLng(
          a.latitude + (b.latitude - a.latitude) * t,
          a.longitude + (b.longitude - a.longitude) * t,
        ),
      );
    }
  }
  return out;
}

double _asinh(double x) => math.log(x + math.sqrt(x * x + 1));

double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
