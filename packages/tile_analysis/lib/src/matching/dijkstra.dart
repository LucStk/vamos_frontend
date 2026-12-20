import 'dart:typed_data';

import 'package:tile_analysis/src/matching/graph/road_graph.dart';

/// Un point de départ : un nœud, déjà atteint avec ce coût et cette longueur.
typedef DijkstraSeed = ({int node, double cost, double length});

/// Plus courts chemins (par coût) depuis quelques nœuds de départ, bornés.
///
/// Les tableaux sont alloués une fois pour le graphe, et réutilisés d'une
/// recherche à l'autre (un numéro de passage dit ce qui est à jour) : le
/// recalage en lance des milliers.
class BoundedDijkstra {
  BoundedDijkstra(this.graph)
    : _cost = Float64List(graph.nodeCount),
      _length = Float64List(graph.nodeCount),
      _pred = Int32List(graph.nodeCount),
      _stamp = Int32List(graph.nodeCount),
      _settled = Int32List(graph.nodeCount);

  final RoadGraph graph;
  final Float64List _cost;
  final Float64List _length;

  /// L'entrée d'adjacence (arête × 2 + sens) par laquelle on a atteint le
  /// nœud ; -1 : un départ.
  final Int32List _pred;
  final Int32List _stamp;
  final Int32List _settled;
  int _run = 0;

  final _heap = _MinHeap();

  /// Lance une recherche depuis [seeds], jusqu'à [maxCost], ou dès que tous
  /// les nœuds de [targets] sont fixés.
  void run(List<DijkstraSeed> seeds, double maxCost, Set<int> targets) {
    _run++;
    _heap.clear();
    for (final s in seeds) {
      if (s.cost > maxCost) continue;
      if (_stamp[s.node] == _run && _cost[s.node] <= s.cost) continue;
      _stamp[s.node] = _run;
      _cost[s.node] = s.cost;
      _length[s.node] = s.length;
      _pred[s.node] = -1;
      _heap.push(s.cost, s.node);
    }
    var remaining = targets.length;
    final adjStart = graph.adjStart;
    final adj = graph.adjEntries;
    while (_heap.isNotEmpty) {
      final c = _heap.topCost;
      final n = _heap.pop();
      if (_settled[n] == _run) continue;
      if (c > _cost[n]) continue;
      _settled[n] = _run;
      if (targets.contains(n) && --remaining == 0) return;
      for (var k = adjStart[n]; k < adjStart[n + 1]; k++) {
        final entry = adj[k];
        final e = entry ~/ 2;
        final backward = entry.isOdd;
        final next = backward ? graph.edgeFrom[e] : graph.edgeTo[e];
        final perMeter = backward
            ? graph.edgeBackwardCost[e]
            : graph.edgeForwardCost[e];
        final len = graph.edgeLength[e];
        final nc = c + len * perMeter;
        if (nc > maxCost) continue;
        if (_stamp[next] == _run && _cost[next] <= nc) continue;
        _stamp[next] = _run;
        _cost[next] = nc;
        _length[next] = _length[n] + len;
        _pred[next] = entry;
        _heap.push(nc, next);
      }
    }
  }

  bool reached(int node) => _stamp[node] == _run;

  /// Coût jusqu'à [node] ; infini s'il n'a pas été atteint.
  double costTo(int node) =>
      _stamp[node] == _run ? _cost[node] : double.infinity;

  /// Longueur (m) du chemin trouvé jusqu'à [node].
  double lengthTo(int node) =>
      _stamp[node] == _run ? _length[node] : double.infinity;

  /// Les entrées d'adjacence (arête × 2 + sens) du départ jusqu'à [node],
  /// dans l'ordre du parcours.
  List<int> pathTo(int node) {
    final out = <int>[];
    var n = node;
    while (_stamp[n] == _run && _pred[n] >= 0) {
      final entry = _pred[n];
      out.add(entry);
      final e = entry ~/ 2;
      n = entry.isOdd ? graph.edgeTo[e] : graph.edgeFrom[e];
    }
    return out.reversed.toList();
  }
}

/// Tas binaire minimal (coût, nœud), sans suppression : les entrées périmées
/// sont ignorées à la sortie.
class _MinHeap {
  final _costs = <double>[];
  final _nodes = <int>[];

  bool get isNotEmpty => _costs.isNotEmpty;
  double get topCost => _costs.first;

  void clear() {
    _costs.clear();
    _nodes.clear();
  }

  void push(double cost, int node) {
    _costs.add(cost);
    _nodes.add(node);
    var i = _costs.length - 1;
    while (i > 0) {
      final parent = (i - 1) ~/ 2;
      if (_costs[parent] <= _costs[i]) break;
      _swap(i, parent);
      i = parent;
    }
  }

  int pop() {
    final top = _nodes.first;
    final lastCost = _costs.removeLast();
    final lastNode = _nodes.removeLast();
    if (_costs.isNotEmpty) {
      _costs[0] = lastCost;
      _nodes[0] = lastNode;
      var i = 0;
      final n = _costs.length;
      while (true) {
        final l = i * 2 + 1;
        final r = l + 1;
        var m = i;
        if (l < n && _costs[l] < _costs[m]) m = l;
        if (r < n && _costs[r] < _costs[m]) m = r;
        if (m == i) break;
        _swap(i, m);
        i = m;
      }
    }
    return top;
  }

  void _swap(int a, int b) {
    final c = _costs[a];
    _costs[a] = _costs[b];
    _costs[b] = c;
    final n = _nodes[a];
    _nodes[a] = _nodes[b];
    _nodes[b] = n;
  }
}
