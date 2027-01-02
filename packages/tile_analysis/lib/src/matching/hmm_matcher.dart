import 'dart:math' as math;
import 'dart:typed_data';

import 'package:tile_analysis/src/matching/graph/road_graph.dart';
import 'package:tile_analysis/src/matching/dijkstra.dart';
import 'package:tile_analysis/src/matching/match_params.dart';

/// Un point du tracé rééchantillonné, en mètres.
typedef SketchSample = ({double x, double y});

/// Une chaîne de points recalés d'un seul tenant : sa géométrie (x0, y0…).
/// Entre deux chaînes, le réseau manque : le tracé reste tel que dessiné.
class MatchedChain {
  const MatchedChain({
    required this.firstSample,
    required this.lastSample,
    required this.xy,
  });

  /// Les points du tracé rééchantillonné qu'elle couvre (inclus).
  final int firstSample;
  final int lastSample;

  final List<double> xy;
}

/// Un candidat : la projection d'un point du tracé sur une arête.
class _Candidate {
  _Candidate(this.p, this.emission);

  final EdgeProjection p;

  /// log P(point | candidat).
  final double emission;
}

/// Recalage d'un tracé sur [graph] par modèle de Markov caché (Newson &
/// Krumm 2009), adapté au dessin à main levée :
///
/// - l'imprécision σ vient du zoom du dessin (passée en paramètre) ;
/// - la transition compare la longueur de la route à la longueur du *trait
///   dessiné* entre les deux points (et non au vol d'oiseau, comme pour un
///   GPS) ;
/// - la route entre candidats est cherchée par un Dijkstra borné ;
/// - quand aucune transition n'est possible, la chaîne est coupée et reprend
///   au point suivant (trou du réseau, dessin hors des voies).
class HmmMatcher {
  HmmMatcher(
    this.graph, {
    required this.sigma,
    this.params = const MatchParams(),
  }) : _search = BoundedDijkstra(graph);

  final RoadGraph graph;
  final double sigma;
  final MatchParams params;
  final BoundedDijkstra _search;

  /// Recherches de plus court chemin lancées (pour les statistiques).
  int searches = 0;

  /// Rééchantillonne [sketch] (x0, y0, x1, y1…, en mètres) à pas constant,
  /// après l'avoir simplifié : un doigt tremble à l'échelle du pixel (des
  /// dizaines de mètres à faible zoom), et suivre chaque tremblement
  /// multiplierait les points et pousserait aux détours.
  List<SketchSample> resample(List<double> rawSketch) {
    final sketch = simplifyPolyline(rawSketch, sigma / 2);
    final step = params.stepFor(sigma);
    final out = <SketchSample>[];
    if (sketch.length < 2) return out;
    out.add((x: sketch[0], y: sketch[1]));
    var carry = 0.0;
    for (var i = 2; i + 1 < sketch.length; i += 2) {
      final ax = sketch[i - 2], ay = sketch[i - 1];
      final bx = sketch[i], by = sketch[i + 1];
      final len = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
      if (len <= 0) continue;
      var d = step - carry;
      while (d <= len) {
        final t = d / len;
        out.add((x: ax + (bx - ax) * t, y: ay + (by - ay) * t));
        d += step;
      }
      carry = len - (d - step);
    }
    final lx = sketch[sketch.length - 2], ly = sketch[sketch.length - 1];
    final last = out.last;
    if ((last.x - lx).abs() > 1e-6 || (last.y - ly).abs() > 1e-6) {
      out.add((x: lx, y: ly));
    }
    return out;
  }

  /// Recale les points [samples] (déjà rééchantillonnés).
  List<MatchedChain> match(List<SketchSample> samples) {
    final radius = params.radiusFor(sigma);
    final beta = params.betaFor(sigma);
    final twoSigma2 = 2 * sigma * sigma;

    // Candidats de chaque point.
    final columns = [
      for (final s in samples)
        [
          for (final p
              in graph.project(s.x, s.y, radius).take(params.maxCandidates))
            _Candidate(p, -(p.distance * p.distance) / twoSigma2),
        ],
    ];

    final chains = <MatchedChain>[];
    // Viterbi, colonne par colonne. Une chaîne ouverte : ses scores et ses
    // retours en arrière.
    var chainStart = -1;
    var scores = Float64List(0);
    final back = <Int32List>[];

    void closeChain(int end) {
      if (chainStart < 0 || end < chainStart) return;
      // Le meilleur candidat du dernier point, puis les retours en arrière.
      var best = 0;
      for (var k = 1; k < scores.length; k++) {
        if (scores[k] > scores[best]) best = k;
      }
      final chosen = List<int>.filled(end - chainStart + 1, 0);
      chosen[chosen.length - 1] = best;
      for (var i = end; i > chainStart; i--) {
        final at = i - chainStart;
        chosen[at - 1] = back[at][chosen[at]];
      }
      final picked = [
        for (var i = chainStart; i <= end; i++)
          columns[i][chosen[i - chainStart]],
      ];
      chains.add(
        MatchedChain(
          firstSample: chainStart,
          lastSample: end,
          xy: _reconstruct(picked, [
            for (var i = chainStart + 1; i <= end; i++)
              _distance(samples[i - 1], samples[i]),
          ]),
        ),
      );
      chainStart = -1;
      back.clear();
    }

    void openChain(int i) {
      chainStart = i;
      scores = Float64List.fromList([for (final c in columns[i]) c.emission]);
      back
        ..clear()
        ..add(
          Int32List(columns[i].length)..fillRange(0, columns[i].length, -1),
        );
    }

    for (var i = 0; i < samples.length; i++) {
      final column = columns[i];
      if (column.isEmpty) {
        // Pas de voie à portée : la chaîne s'arrête au point d'avant.
        closeChain(i - 1);
        continue;
      }
      if (chainStart < 0) {
        openChain(i);
        continue;
      }

      final previous = columns[i - 1];
      final drawn = _distance(samples[i - 1], samples[i]);
      final next = Float64List(column.length)
        ..fillRange(0, column.length, double.negativeInfinity);
      final from = Int32List(column.length)..fillRange(0, column.length, -1);

      var bestPrev = double.negativeInfinity;
      for (final s in scores) {
        if (s > bestPrev) bestPrev = s;
      }
      for (var k = 0; k < previous.length; k++) {
        if (scores[k] < bestPrev - params.pruneMargin) continue;
        final routes = _routes(previous[k].p, column, drawn);
        for (var j = 0; j < column.length; j++) {
          final r = routes[j];
          if (r == null) continue;
          final transition =
              -((r.length - drawn).abs() +
                  params.classWeight * (r.cost - r.length)) /
              beta;
          final score = scores[k] + transition + column[j].emission;
          if (score > next[j]) {
            next[j] = score;
            from[j] = k;
          }
        }
      }

      if (next.every((s) => s == double.negativeInfinity)) {
        // Aucune route ne relie ce point au précédent : on coupe, et une
        // nouvelle chaîne part d'ici.
        closeChain(i - 1);
        openChain(i);
        continue;
      }
      scores = next;
      back.add(from);
    }
    closeChain(samples.length - 1);
    return chains;
  }

  double _maxCost(double drawn) =>
      params.routeFactor * (drawn + 2 * sigma) + 200;

  /// Les routes (coût, longueur) du candidat [a] vers chacun de [targets].
  /// Null : pas de route dans la borne.
  List<({double cost, double length})?> _routes(
    EdgeProjection a,
    List<_Candidate> targets,
    double drawn,
  ) {
    final maxCost = _maxCost(drawn);
    final nodes = <int>{};
    for (final t in targets) {
      nodes
        ..add(graph.edgeFrom[t.p.edge])
        ..add(graph.edgeTo[t.p.edge]);
    }
    searches++;
    _search.run(_seeds(a), maxCost, nodes);
    return [for (final t in targets) _best(a, t.p)?.route];
  }

  /// Les départs depuis le point [a], au milieu de son arête : vers chacune
  /// de ses extrémités, si le sens le permet.
  List<DijkstraSeed> _seeds(EdgeProjection a) {
    final e = a.edge;
    final len = graph.edgeLength[e];
    return [
      if (graph.edgeForwardCost[e].isFinite)
        (
          node: graph.edgeTo[e],
          cost: (len - a.offset) * graph.edgeForwardCost[e],
          length: len - a.offset,
        ),
      if (graph.edgeBackwardCost[e].isFinite)
        (
          node: graph.edgeFrom[e],
          cost: a.offset * graph.edgeBackwardCost[e],
          length: a.offset,
        ),
    ];
  }

  /// La meilleure façon d'aller de [a] à [b], d'après la dernière recherche
  /// lancée depuis [a] : rester sur l'arête, ou passer par le graphe en
  /// entrant dans l'arête de [b] par l'une de ses extrémités.
  ({({double cost, double length}) route, _Way way})? _best(
    EdgeProjection a,
    EdgeProjection b,
  ) {
    ({double cost, double length})? route;
    _Way? way;
    void consider(double cost, double length, _Way w) {
      if (!cost.isFinite) return;
      if (route == null || cost < route!.cost) {
        route = (cost: cost, length: length);
        way = w;
      }
    }

    final eb = b.edge;
    final lenB = graph.edgeLength[eb];

    if (a.edge == eb) {
      final d = b.offset - a.offset;
      // Un léger recul sur la même arête (le point suivant se projette un
      // peu en arrière) : on reste sur place, plutôt que de faire demi-tour.
      if (d < 0 && -d <= _stayTolerance) {
        consider(0, 0, const _Way.stay());
      } else if (d >= 0 && graph.edgeForwardCost[eb].isFinite) {
        consider(d * graph.edgeForwardCost[eb], d, const _Way.along());
      } else if (d < 0 && graph.edgeBackwardCost[eb].isFinite) {
        consider(-d * graph.edgeBackwardCost[eb], -d, const _Way.along());
      }
    }

    // Entrer dans l'arête de b par son début (et la suivre dans son sens)…
    final from = graph.edgeFrom[eb];
    if (graph.edgeForwardCost[eb].isFinite && _search.reached(from)) {
      consider(
        _search.costTo(from) + b.offset * graph.edgeForwardCost[eb],
        _search.lengthTo(from) + b.offset,
        _Way.via(from),
      );
    }
    // … ou par sa fin (et la remonter).
    final to = graph.edgeTo[eb];
    if (graph.edgeBackwardCost[eb].isFinite && _search.reached(to)) {
      consider(
        _search.costTo(to) + (lenB - b.offset) * graph.edgeBackwardCost[eb],
        _search.lengthTo(to) + (lenB - b.offset),
        _Way.via(to),
      );
    }
    final r = route;
    final w = way;
    if (r == null || w == null) return null;
    return (route: r, way: w);
  }

  /// Recul toléré sur une même arête (m) : l'imprécision du dessin vaut
  /// aussi le long de la voie.
  double get _stayTolerance => math.max(5.0, sigma);

  /// La géométrie d'une chaîne : de candidat en candidat, la route trouvée.
  ///
  /// [drawn] : la longueur du trait entre deux candidats. Elle borne la
  /// recherche, comme dans [match] : sans borne, un bout de voie hors
  /// d'atteinte (sens unique, impasse) ferait parcourir tout le réseau.
  List<double> _reconstruct(List<_Candidate> picked, List<double> drawn) {
    final xy = <double>[picked.first.p.x, picked.first.p.y];
    for (var i = 1; i < picked.length; i++) {
      final a = picked[i - 1].p;
      final b = picked[i].p;
      ({({double cost, double length}) route, _Way way})? search(double max) {
        searches++;
        _search.run(_seeds(a), max, {
          graph.edgeFrom[b.edge],
          graph.edgeTo[b.edge],
        });
        return _best(a, b);
      }

      // Resté sur place au point d'avant, [a] a bougé : la route peut alors
      // dépasser la borne.
      final best = search(_maxCost(drawn[i - 1])) ?? search(double.infinity);
      if (best == null) {
        xy.addAll([b.x, b.y]);
        continue;
      }
      switch (best.way) {
        case _Way(kind: _WayKind.stay):
          // On reste au point d'avant : c'est de là que part la suite, sans
          // quoi le tracé ferait un petit aller-retour.
          picked[i] = picked[i - 1];
        case _Way(kind: _WayKind.along):
          xy.addAll(graph.slice(a.edge, a.offset, b.offset));
        case _Way(kind: _WayKind.via, :final node):
          final path = _search.pathTo(node);
          // Sortie de l'arête de a, par l'extrémité où commence le chemin.
          final exit = path.isEmpty
              ? node
              : (path.first.isOdd
                    ? graph.edgeTo[path.first ~/ 2]
                    : graph.edgeFrom[path.first ~/ 2]);
          final exitOffset =
              exit == graph.edgeTo[a.edge] &&
                  graph.edgeForwardCost[a.edge].isFinite
              ? graph.edgeLength[a.edge]
              : 0.0;
          xy.addAll(graph.slice(a.edge, a.offset, exitOffset));
          for (final entry in path) {
            final e = entry ~/ 2;
            final len = graph.edgeLength[e];
            xy.addAll(
              entry.isOdd ? graph.slice(e, len, 0) : graph.slice(e, 0, len),
            );
          }
          // Entrée dans l'arête de b, jusqu'à son point.
          final entryOffset = node == graph.edgeFrom[b.edge]
              ? 0.0
              : graph.edgeLength[b.edge];
          xy.addAll(graph.slice(b.edge, entryOffset, b.offset));
      }
    }
    return cleanPath(xy);
  }
}

enum _WayKind { stay, along, via }

/// Comment on va d'un candidat au suivant.
class _Way {
  const _Way.stay() : kind = _WayKind.stay, node = -1;
  const _Way.along() : kind = _WayKind.along, node = -1;
  const _Way.via(this.node) : kind = _WayKind.via;

  final _WayKind kind;

  /// Pour [_WayKind.via] : le nœud par lequel on entre dans l'arête cible.
  final int node;
}

double _distance(SketchSample a, SketchSample b) =>
    math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));

/// Nettoie une géométrie (x0, y0…) : points répétés, et allers-retours
/// (A → B → A) que laissent les jonctions entre routes de candidats voisins.
List<double> cleanPath(List<double> xy, {double tolerance = 0.5}) {
  final pts = <(double, double)>[];
  bool same((double, double) a, (double, double) b) =>
      (a.$1 - b.$1).abs() <= tolerance && (a.$2 - b.$2).abs() <= tolerance;
  for (var i = 0; i + 1 < xy.length; i += 2) {
    final p = (xy[i], xy[i + 1]);
    if (pts.isNotEmpty && same(pts.last, p)) continue;
    // A → B → A : on retire B et le A de retour.
    if (pts.length >= 2 && same(pts[pts.length - 2], p)) {
      pts.removeLast();
      continue;
    }
    pts.add(p);
  }
  return [
    for (final p in pts) ...[p.$1, p.$2],
  ];
}

/// Simplifie une ligne (x0, y0…) par Douglas–Peucker : on ne garde que les
/// points qui s'écartent de plus de [tolerance] mètres de la corde.
List<double> simplifyPolyline(List<double> xy, double tolerance) {
  final n = xy.length ~/ 2;
  if (n < 3) return List.of(xy);
  final keep = List<bool>.filled(n, false);
  keep[0] = true;
  keep[n - 1] = true;
  final stack = <(int, int)>[(0, n - 1)];
  while (stack.isNotEmpty) {
    final (i, j) = stack.removeLast();
    if (j <= i + 1) continue;
    final ax = xy[i * 2], ay = xy[i * 2 + 1];
    final bx = xy[j * 2], by = xy[j * 2 + 1];
    var best = -1;
    var bestD = tolerance;
    for (var k = i + 1; k < j; k++) {
      final d = projectOnSegment(
        xy[k * 2],
        xy[k * 2 + 1],
        ax,
        ay,
        bx,
        by,
      ).distance;
      if (d > bestD) {
        bestD = d;
        best = k;
      }
    }
    if (best >= 0) {
      keep[best] = true;
      stack
        ..add((i, best))
        ..add((best, j));
    }
  }
  return [
    for (var k = 0; k < n; k++)
      if (keep[k]) ...[xy[k * 2], xy[k * 2 + 1]],
  ];
}
