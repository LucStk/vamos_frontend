import 'dart:math' as math;
import 'dart:typed_data';

import 'package:sketch_matching/src/graph/road_profile.dart';

/// Le réseau routier, en graphe orienté : des nœuds (carrefours, extrémités)
/// reliés par des arêtes qui gardent leur géométrie (en mètres, repère
/// local) et leur coût dans chaque sens.
class RoadGraph {
  RoadGraph._({
    required this.nodeX,
    required this.nodeY,
    required this.edgeFrom,
    required this.edgeTo,
    required this.edgeGeometry,
    required this.edgeCumLength,
    required this.edgeLength,
    required this.edgeForwardCost,
    required this.edgeBackwardCost,
    required this.adjStart,
    required this.adjEntries,
    required _SegmentGrid index,
  }) : _index = index;

  final Float64List nodeX;
  final Float64List nodeY;

  final Int32List edgeFrom;
  final Int32List edgeTo;

  /// Géométrie de chaque arête : x0, y0, x1, y1… du nœud `from` au nœud `to`.
  final List<Float64List> edgeGeometry;

  /// Longueur cumulée à chaque sommet de l'arête (0 au premier).
  final List<Float64List> edgeCumLength;

  final Float64List edgeLength;

  /// Coût par mètre dans le sens from → to ; infini : interdit.
  final Float64List edgeForwardCost;

  /// Coût par mètre dans le sens to → from ; infini : interdit.
  final Float64List edgeBackwardCost;

  /// Arêtes sortantes du nœud n : `adjEntries[adjStart[n] .. adjStart[n+1]]`,
  /// chacune `edge * 2 + sens` (0 : from → to, 1 : to → from).
  final Int32List adjStart;
  final Int32List adjEntries;

  final _SegmentGrid _index;

  int get nodeCount => nodeX.length;
  int get edgeCount => edgeFrom.length;

  /// Les arêtes à moins de [radius] mètres de ([x], [y]) : pour chacune, son
  /// point le plus proche. Triées par distance croissante.
  List<EdgeProjection> project(double x, double y, double radius) {
    final best = <int, EdgeProjection>{};
    _index.visit(x - radius, y - radius, x + radius, y + radius, (entry) {
      final edge = entry ~/ _SegmentGrid.maxSegments;
      final seg = entry % _SegmentGrid.maxSegments;
      final g = edgeGeometry[edge];
      final ax = g[seg * 2], ay = g[seg * 2 + 1];
      final bx = g[seg * 2 + 2], by = g[seg * 2 + 3];
      final p = projectOnSegment(x, y, ax, ay, bx, by);
      if (p.distance > radius) return;
      final known = best[edge];
      if (known != null && known.distance <= p.distance) return;
      final segLength = edgeCumLength[edge][seg + 1] - edgeCumLength[edge][seg];
      best[edge] = EdgeProjection(
        edge: edge,
        offset: edgeCumLength[edge][seg] + p.t * segLength,
        x: p.x,
        y: p.y,
        distance: p.distance,
      );
    });
    return best.values.toList()
      ..sort((a, b) => a.distance.compareTo(b.distance));
  }

  /// Le point de l'arête [edge] à [offset] mètres de son début.
  ({double x, double y}) pointAt(int edge, double offset) {
    final g = edgeGeometry[edge];
    final cum = edgeCumLength[edge];
    final o = offset.clamp(0.0, edgeLength[edge]);
    var i = 0;
    while (i < cum.length - 2 && cum[i + 1] < o) {
      i++;
    }
    final span = cum[i + 1] - cum[i];
    final t = span <= 0 ? 0.0 : (o - cum[i]) / span;
    return (
      x: g[i * 2] + (g[i * 2 + 2] - g[i * 2]) * t,
      y: g[i * 2 + 1] + (g[i * 2 + 3] - g[i * 2 + 1]) * t,
    );
  }

  /// La portion de l'arête [edge] entre [from] et [to] mètres, dans ce sens
  /// (à l'envers si [to] < [from]) : x0, y0, x1, y1…
  List<double> slice(int edge, double from, double to) {
    final g = edgeGeometry[edge];
    final cum = edgeCumLength[edge];
    final lo = math.min(from, to);
    final hi = math.max(from, to);
    final a = pointAt(edge, lo);
    final b = pointAt(edge, hi);
    final out = <double>[a.x, a.y];
    for (var i = 1; i < cum.length - 1; i++) {
      if (cum[i] > lo && cum[i] < hi) out.addAll([g[i * 2], g[i * 2 + 1]]);
    }
    out.addAll([b.x, b.y]);
    if (to >= from) return out;
    // À l'envers : on retourne la liste de points.
    final reversed = <double>[];
    for (var i = out.length - 2; i >= 0; i -= 2) {
      reversed.addAll([out[i], out[i + 1]]);
    }
    return reversed;
  }
}

/// Le point d'une arête le plus proche d'un point donné.
class EdgeProjection {
  const EdgeProjection({
    required this.edge,
    required this.offset,
    required this.x,
    required this.y,
    required this.distance,
  });

  final int edge;

  /// Distance depuis le début de l'arête, le long de sa géométrie (m).
  final double offset;
  final double x;
  final double y;

  /// Distance au point projeté (m).
  final double distance;
}

/// Projection de (px, py) sur le segment a–b : paramètre t (0..1), point et
/// distance.
({double t, double x, double y, double distance}) projectOnSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final dx = bx - ax;
  final dy = by - ay;
  final len2 = dx * dx + dy * dy;
  var t = len2 <= 0 ? 0.0 : ((px - ax) * dx + (py - ay) * dy) / len2;
  t = t.clamp(0.0, 1.0);
  final x = ax + dx * t;
  final y = ay + dy * t;
  final ex = px - x;
  final ey = py - y;
  return (t: t, x: x, y: y, distance: math.sqrt(ex * ex + ey * ey));
}

/// Construit un [RoadGraph] à partir de lignes (les voies des tuiles, déjà en
/// mètres) :
///
/// 1. chaque ligne est découpée en segments, rangés dans une grille ;
/// 2. deux segments qui se croisent au même niveau donnent un point de
///    coupure sur chacun ; l'extrémité d'une ligne posée sur une autre (un
///    carrefour en T, la jonction entre deux tuiles) en donne un aussi, quel
///    que soit le niveau ;
/// 3. les lignes sont coupées à ces points, et les points proches de moins
///    de [snap] mètres deviennent un même nœud.
class RoadGraphBuilder {
  RoadGraphBuilder(this.mobility, {this.snap = 1.5});

  final MatchMobility mobility;

  /// Distance (m) sous laquelle deux extrémités se rejoignent.
  final double snap;

  final _lines = <_Line>[];

  int get lineCount => _lines.length;

  /// Ajoute une voie ([xy] : x0, y0, x1, y1…, en mètres). Ignorée si la
  /// mobilité ne peut l'emprunter dans aucun sens.
  void addLine(List<double> xy, RoadAttributes attributes) {
    if (xy.length < 4) return;
    final cost = roadCost(attributes, mobility);
    if (cost.forward == null && cost.backward == null) return;
    _lines.add(
      _Line(
        Float64List.fromList(xy),
        forward: cost.forward ?? double.infinity,
        backward: cost.backward ?? double.infinity,
        level: attributes.level,
      ),
    );
  }

  RoadGraph build() {
    // 1. Segments et grille.
    final segLine = <int>[];
    final segIndex = <int>[];
    for (var l = 0; l < _lines.length; l++) {
      final n = _lines[l].vertexCount;
      for (var i = 0; i < n - 1; i++) {
        segLine.add(l);
        segIndex.add(i);
      }
    }
    final grid = _SegmentGrid(cell: 50);
    for (var s = 0; s < segLine.length; s++) {
      final line = _lines[segLine[s]];
      final i = segIndex[s];
      grid.insert(
        s,
        math.min(line.x(i), line.x(i + 1)) - snap,
        math.min(line.y(i), line.y(i + 1)) - snap,
        math.max(line.x(i), line.x(i + 1)) + snap,
        math.max(line.y(i), line.y(i + 1)) + snap,
      );
    }

    // 2. Points de coupure, en paramètre de ligne : index du segment + t.
    final cuts = [
      for (final line in _lines) <double>[0, (line.vertexCount - 1).toDouble()],
    ];
    grid.forEachPair((s1, s2) {
      _cutPair(segLine[s1], segIndex[s1], segLine[s2], segIndex[s2], cuts);
    });

    // 3. Découpe, nœuds, arêtes.
    final nodes = _NodeSnapper(snap);
    final edgeFrom = <int>[];
    final edgeTo = <int>[];
    final edgeGeometry = <Float64List>[];
    final edgeForward = <double>[];
    final edgeBackward = <double>[];
    for (var l = 0; l < _lines.length; l++) {
      final line = _lines[l];
      final params = cuts[l]..sort();
      for (var k = 0; k + 1 < params.length; k++) {
        final p0 = params[k];
        final p1 = params[k + 1];
        if (p1 - p0 < 1e-9) continue;
        final xy = line.between(p0, p1);
        if (_length(xy) < 0.01) continue;
        final from = nodes.nodeAt(xy[0], xy[1]);
        final to = nodes.nodeAt(xy[xy.length - 2], xy[xy.length - 1]);
        if (from == to && _length(xy) < snap * 2) continue;
        // Les extrémités tombent exactement sur leurs nœuds.
        xy[0] = nodes.x[from];
        xy[1] = nodes.y[from];
        xy[xy.length - 2] = nodes.x[to];
        xy[xy.length - 1] = nodes.y[to];
        edgeFrom.add(from);
        edgeTo.add(to);
        edgeGeometry.add(Float64List.fromList(xy));
        edgeForward.add(line.forward);
        edgeBackward.add(line.backward);
      }
    }

    // Longueurs.
    final cumLengths = <Float64List>[];
    final lengths = Float64List(edgeGeometry.length);
    for (var e = 0; e < edgeGeometry.length; e++) {
      final g = edgeGeometry[e];
      final cum = Float64List(g.length ~/ 2);
      for (var i = 1; i < cum.length; i++) {
        final dx = g[i * 2] - g[i * 2 - 2];
        final dy = g[i * 2 + 1] - g[i * 2 - 1];
        cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy);
      }
      cumLengths.add(cum);
      lengths[e] = cum.last;
    }

    // Adjacence (CSR).
    final nodeCount = nodes.count;
    final degree = Int32List(nodeCount + 1);
    for (var e = 0; e < edgeFrom.length; e++) {
      if (edgeForward[e].isFinite) degree[edgeFrom[e]]++;
      if (edgeBackward[e].isFinite) degree[edgeTo[e]]++;
    }
    final adjStart = Int32List(nodeCount + 1);
    for (var n = 0; n < nodeCount; n++) {
      adjStart[n + 1] = adjStart[n] + degree[n];
    }
    final fill = Int32List.fromList(adjStart.sublist(0, nodeCount));
    final adjEntries = Int32List(adjStart[nodeCount]);
    for (var e = 0; e < edgeFrom.length; e++) {
      if (edgeForward[e].isFinite) adjEntries[fill[edgeFrom[e]]++] = e * 2;
      if (edgeBackward[e].isFinite) adjEntries[fill[edgeTo[e]]++] = e * 2 + 1;
    }

    // Index des arêtes, pour chercher les candidats.
    final index = _SegmentGrid(cell: 50);
    for (var e = 0; e < edgeGeometry.length; e++) {
      final g = edgeGeometry[e];
      for (var i = 0; i + 3 < g.length; i += 2) {
        index.insert(
          e * _SegmentGrid.maxSegments + i ~/ 2,
          math.min(g[i], g[i + 2]),
          math.min(g[i + 1], g[i + 3]),
          math.max(g[i], g[i + 2]),
          math.max(g[i + 1], g[i + 3]),
        );
      }
    }

    return RoadGraph._(
      nodeX: Float64List.fromList(nodes.x),
      nodeY: Float64List.fromList(nodes.y),
      edgeFrom: Int32List.fromList(edgeFrom),
      edgeTo: Int32List.fromList(edgeTo),
      edgeGeometry: edgeGeometry,
      edgeCumLength: cumLengths,
      edgeLength: lengths,
      edgeForwardCost: Float64List.fromList(edgeForward),
      edgeBackwardCost: Float64List.fromList(edgeBackward),
      adjStart: adjStart,
      adjEntries: adjEntries,
      index: index,
    );
  }

  /// Compare deux segments (de lignes [l1], [l2], d'index [i1], [i2]) et note
  /// les points de coupure qu'ils imposent.
  void _cutPair(int l1, int i1, int l2, int i2, List<List<double>> cuts) {
    // Deux segments qui se suivent dans une même ligne se touchent déjà.
    if (l1 == l2 && (i1 - i2).abs() <= 1) return;
    final a = _lines[l1];
    final b = _lines[l2];
    final ax = a.x(i1), ay = a.y(i1), bx = a.x(i1 + 1), by = a.y(i1 + 1);
    final cx = b.x(i2), cy = b.y(i2), dx = b.x(i2 + 1), dy = b.y(i2 + 1);

    // Croisement au même niveau (extrémités des segments comprises : deux
    // voies qui passent par un même sommet).
    if (a.level == b.level) {
      final hit = _intersect(ax, ay, bx, by, cx, cy, dx, dy);
      if (hit != null) {
        cuts[l1].add(i1 + hit.t);
        cuts[l2].add(i2 + hit.u);
      }
    }

    // Extrémité d'une ligne posée sur l'autre segment : carrefour en T,
    // jonction de tuiles. Quel que soit le niveau (une rampe rejoint un pont).
    // Le point (px, py) posé sur le segment [onIndex] de la ligne [onLine] ?
    void endOn(double px, double py, int onLine, int onIndex) {
      final on = _lines[onLine];
      final p = projectOnSegment(
        px,
        py,
        on.x(onIndex),
        on.y(onIndex),
        on.x(onIndex + 1),
        on.y(onIndex + 1),
      );
      if (p.distance <= snap) cuts[onLine].add(onIndex + p.t);
    }

    if (i1 == 0) endOn(ax, ay, l2, i2);
    if (i1 == a.vertexCount - 2) endOn(bx, by, l2, i2);
    if (i2 == 0) endOn(cx, cy, l1, i1);
    if (i2 == b.vertexCount - 2) endOn(dx, dy, l1, i1);
  }
}

/// Intersection des segments p–q et r–s : paramètres t (sur p–q) et u (sur
/// r–s), entre 0 et 1. Null s'ils ne se coupent pas (ou sont parallèles).
({double t, double u})? _intersect(
  double px,
  double py,
  double qx,
  double qy,
  double rx,
  double ry,
  double sx,
  double sy,
) {
  final d1x = qx - px, d1y = qy - py;
  final d2x = sx - rx, d2y = sy - ry;
  final denom = d1x * d2y - d1y * d2x;
  if (denom.abs() < 1e-12) return null;
  final ox = rx - px, oy = ry - py;
  final t = (ox * d2y - oy * d2x) / denom;
  final u = (ox * d1y - oy * d1x) / denom;
  const eps = 1e-9;
  if (t < -eps || t > 1 + eps || u < -eps || u > 1 + eps) return null;
  return (t: t.clamp(0.0, 1.0), u: u.clamp(0.0, 1.0));
}

double _length(List<double> xy) {
  var total = 0.0;
  for (var i = 2; i + 1 < xy.length; i += 2) {
    final dx = xy[i] - xy[i - 2];
    final dy = xy[i + 1] - xy[i - 1];
    total += math.sqrt(dx * dx + dy * dy);
  }
  return total;
}

class _Line {
  _Line(
    this.xy, {
    required this.forward,
    required this.backward,
    required this.level,
  });

  final Float64List xy;
  final double forward;
  final double backward;
  final int level;

  int get vertexCount => xy.length ~/ 2;
  double x(int i) => xy[i * 2];
  double y(int i) => xy[i * 2 + 1];

  ({double x, double y}) at(double param) {
    final i = param.floor().clamp(0, vertexCount - 2);
    final t = param - i;
    return (
      x: x(i) + (x(i + 1) - x(i)) * t,
      y: y(i) + (y(i + 1) - y(i)) * t,
    );
  }

  /// Les points de la ligne entre les paramètres [p0] et [p1] (p0 < p1).
  List<double> between(double p0, double p1) {
    final a = at(p0);
    final b = at(p1);
    final out = <double>[a.x, a.y];
    for (var i = p0.floor() + 1; i < p1; i++) {
      if (i > p0 && i < p1) out.addAll([x(i), y(i)]);
    }
    out.addAll([b.x, b.y]);
    return out;
  }
}

/// Regroupe les points proches de moins de [snap] mètres en un même nœud.
class _NodeSnapper {
  _NodeSnapper(this.snap);

  final double snap;
  final x = <double>[];
  final y = <double>[];
  final _cells = <int, List<int>>{};

  int get count => x.length;

  int nodeAt(double px, double py) {
    final cx = (px / snap).floor();
    final cy = (py / snap).floor();
    var best = -1;
    var bestD = snap * snap;
    for (var i = -1; i <= 1; i++) {
      for (var j = -1; j <= 1; j++) {
        final list = _cells[_cellKey(cx + i, cy + j)];
        if (list == null) continue;
        for (final n in list) {
          final dx = x[n] - px;
          final dy = y[n] - py;
          final d = dx * dx + dy * dy;
          if (d <= bestD) {
            bestD = d;
            best = n;
          }
        }
      }
    }
    if (best >= 0) return best;
    final id = x.length;
    x.add(px);
    y.add(py);
    (_cells[_cellKey(cx, cy)] ??= <int>[]).add(id);
    return id;
  }
}

/// Clé d'une case de grille (x, y entre -2^20 et 2^20), sans opérations bit à
/// bit (sûr sur le web).
int _cellKey(int cx, int cy) => (cx + 1048576) * 2097152 + (cy + 1048576);

/// Grille régulière d'éléments rectangulaires (des segments), pour ne
/// comparer que des voisins.
class _SegmentGrid {
  _SegmentGrid({required this.cell});

  /// Assez pour l'index d'un segment dans une arête (entrée = arête × ceci +
  /// segment).
  static const maxSegments = 1 << 16;

  final double cell;
  final _cells = <int, List<int>>{};
  final _boxes = <int, (double, double, double, double)>{};

  void insert(int id, double x0, double y0, double x1, double y1) {
    _boxes[id] = (x0, y0, x1, y1);
    for (var cx = (x0 / cell).floor(); cx <= (x1 / cell).floor(); cx++) {
      for (var cy = (y0 / cell).floor(); cy <= (y1 / cell).floor(); cy++) {
        (_cells[_cellKey(cx, cy)] ??= <int>[]).add(id);
      }
    }
  }

  /// Chaque élément dont la case recoupe le rectangle donné (une fois chacun).
  void visit(
    double x0,
    double y0,
    double x1,
    double y1,
    void Function(int id) f,
  ) {
    final seen = <int>{};
    for (var cx = (x0 / cell).floor(); cx <= (x1 / cell).floor(); cx++) {
      for (var cy = (y0 / cell).floor(); cy <= (y1 / cell).floor(); cy++) {
        final list = _cells[_cellKey(cx, cy)];
        if (list == null) continue;
        for (final id in list) {
          if (seen.add(id)) f(id);
        }
      }
    }
  }

  /// Chaque paire d'éléments dont les rectangles se recoupent, une seule fois :
  /// on ne la traite que dans la case qui contient le coin bas-gauche de leur
  /// recouvrement.
  void forEachPair(void Function(int a, int b) f) {
    for (final entry in _cells.entries) {
      final list = entry.value;
      for (var i = 0; i < list.length; i++) {
        final a = _boxes[list[i]]!;
        for (var j = i + 1; j < list.length; j++) {
          final b = _boxes[list[j]]!;
          final ox0 = math.max(a.$1, b.$1);
          final oy0 = math.max(a.$2, b.$2);
          final ox1 = math.min(a.$3, b.$3);
          final oy1 = math.min(a.$4, b.$4);
          if (ox0 > ox1 || oy0 > oy1) continue;
          if (_cellKey((ox0 / cell).floor(), (oy0 / cell).floor()) !=
              entry.key) {
            continue;
          }
          f(list[i], list[j]);
        }
      }
    }
  }
}
