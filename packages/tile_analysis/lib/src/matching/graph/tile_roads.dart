import 'dart:typed_data';

import 'package:tile_analysis/src/geo/local_projection.dart';
import 'package:tile_analysis/src/geo/tile_math.dart';
import 'package:tile_analysis/src/matching/graph/road_graph.dart';
import 'package:tile_analysis/src/matching/graph/road_profile.dart';
import 'package:tile_analysis/src/matching/mvt/mvt_decoder.dart';

/// La couche des voies, dans le schéma OpenMapTiles.
const kTransportationLayer = 'transportation';

/// Ajoute à [builder] les voies de la tuile [tile] ([bytes] : la tuile
/// décompressée), en mètres dans [projection]. Renvoie le nombre de lignes
/// lues.
///
/// Chaque ligne est d'abord coupée au bord exact de la tuile : les tuiles
/// débordent un peu sur leurs voisines (un tampon pour le rendu), et sans
/// cela chaque voie qui traverse un bord serait comptée deux fois. Coupées
/// net, les deux moitiés se rejoignent au même point du bord.
int addTileRoads(
  RoadGraphBuilder builder,
  TileId tile,
  Uint8List bytes,
  LocalProjection projection,
) {
  final layers = decodeMvt(
    bytes,
    layers: const {kTransportationLayer},
    geomTypes: const {MvtGeomType.lineString},
  );
  var count = 0;
  for (final layer in layers) {
    final extent = layer.extent.toDouble();
    for (final feature in layer.features) {
      final attributes = RoadAttributes.fromProperties(feature.properties);
      for (final part in feature.geometry) {
        for (final piece in clipLineToBox(part, 0, 0, extent, extent)) {
          final xy = <double>[];
          for (var i = 0; i + 1 < piece.length; i += 2) {
            final p = tilePointToLatLng(
              tile,
              piece[i],
              piece[i + 1],
              layer.extent,
            );
            final m = projection.project(p);
            xy
              ..add(m.x)
              ..add(m.y);
          }
          builder.addLine(xy, attributes);
          count++;
        }
      }
    }
  }
  return count;
}

/// Découpe une ligne (x0, y0, x1, y1…) au rectangle [x0..x1] × [y0..y1] :
/// les morceaux qui restent dedans (Liang–Barsky, segment par segment).
List<List<double>> clipLineToBox(
  List<num> line,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  final pieces = <List<double>>[];
  var current = <double>[];
  void flush() {
    if (current.length >= 4) pieces.add(current);
    current = <double>[];
  }

  for (var i = 0; i + 3 < line.length; i += 2) {
    final ax = line[i].toDouble(), ay = line[i + 1].toDouble();
    final bx = line[i + 2].toDouble(), by = line[i + 3].toDouble();
    final clipped = _clipSegment(ax, ay, bx, by, x0, y0, x1, y1);
    if (clipped == null) {
      flush();
      continue;
    }
    final (sx, sy, ex, ey) = clipped;
    // Le segment rentre dans la boîte ailleurs qu'au bout du morceau en
    // cours : nouveau morceau.
    if (current.isNotEmpty &&
        (current[current.length - 2] != sx ||
            current[current.length - 1] != sy)) {
      flush();
    }
    if (current.isEmpty) current.addAll([sx, sy]);
    current.addAll([ex, ey]);
    // Il en ressort avant sa fin : le morceau s'arrête là.
    if (ex != bx || ey != by) flush();
  }
  flush();
  return pieces;
}

(double, double, double, double)? _clipSegment(
  double ax,
  double ay,
  double bx,
  double by,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  final dx = bx - ax;
  final dy = by - ay;
  var t0 = 0.0;
  var t1 = 1.0;
  final p = [-dx, dx, -dy, dy];
  final q = [ax - x0, x1 - ax, ay - y0, y1 - ay];
  for (var k = 0; k < 4; k++) {
    if (p[k] == 0) {
      if (q[k] < 0) return null;
      continue;
    }
    final r = q[k] / p[k];
    if (p[k] < 0) {
      if (r > t1) return null;
      if (r > t0) t0 = r;
    } else {
      if (r < t0) return null;
      if (r < t1) t1 = r;
    }
  }
  if (t1 - t0 <= 0) return null;
  return (
    t0 == 0 ? ax : ax + dx * t0,
    t0 == 0 ? ay : ay + dy * t0,
    t1 == 1 ? bx : ax + dx * t1,
    t1 == 1 ? by : ay + dy * t1,
  );
}
