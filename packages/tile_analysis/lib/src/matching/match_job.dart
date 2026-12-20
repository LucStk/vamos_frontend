import 'dart:math' as math;
import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:tile_analysis/src/geo/local_projection.dart';
import 'package:tile_analysis/src/geo/tile_math.dart';
import 'package:tile_analysis/src/matching/graph/road_graph.dart';
import 'package:tile_analysis/src/matching/graph/road_profile.dart';
import 'package:tile_analysis/src/matching/graph/tile_roads.dart';
import 'package:tile_analysis/src/matching/hmm_matcher.dart';
import 'package:tile_analysis/src/matching/match_params.dart';
import 'package:tile_analysis/src/matching/match_result.dart';

/// Tout ce qu'il faut pour recaler un tracé : de simples données, à passer
/// telles quelles à un isolate (`Isolate.run`, `compute`).
class MatchJob {
  const MatchJob({
    required this.sketch,
    required this.drawZoom,
    required this.mobility,
    required this.tiles,
    this.params,
  });

  /// Le tracé dessiné.
  final List<LatLng> sketch;

  /// Le zoom de la carte pendant le dessin : il fixe l'imprécision σ.
  final double drawZoom;

  final MatchMobility mobility;

  /// Les tuiles de [tilesFor], décompressées. Une tuile absente (pas encore
  /// chargée, hors ligne) laisse simplement un trou dans le réseau.
  final Map<TileId, Uint8List> tiles;

  /// Null : les réglages de la mobilité ([MatchParams.forMobility]).
  final MatchParams? params;
}

/// Le zoom des tuiles à décoder pour [mobility] et un tracé de [length]
/// mètres.
///
/// z14 est le seul zoom complet (chemins, tram, métro, voies de service) ;
/// les zooms plus bas sont simplifiés et n'ont que les grands axes. Pour un
/// long trajet en train ou en bateau, ces grands axes suffisent, et une tuile
/// z12 couvre 16 fois plus de terrain.
int matchTileZoomFor(MatchMobility mobility, double length) =>
    switch (mobility) {
      // Grandes lignes (rail, voie étroite, tram-train) dès z12 ; tram, métro
      // et voies de service seulement en z14 : pour un trajet urbain.
      MatchMobility.train => length <= 20000 ? kMatchTileZoom : 12,
      // Les lignes de ferry sont présentes, simplifiées, à tous les zooms.
      MatchMobility.boat => 12,
      _ => kMatchTileZoom,
    };

/// σ (m) pour un tracé dessiné au zoom [drawZoom].
double sigmaForSketch(
  List<LatLng> sketch,
  double drawZoom, {
  MatchParams params = const MatchParams(),
}) => params.sigmaFor(
  metersPerPixel(drawZoom, sketch.isEmpty ? 0 : sketch.first.latitude),
);

/// Les tuiles à charger pour recaler [sketch] : celles qui couvrent le tracé,
/// élargi du rayon de recherche des candidats, au zoom qui convient à la
/// mobilité ([matchTileZoomFor]).
Set<TileId> tilesFor(
  List<LatLng> sketch,
  double drawZoom, {
  MatchMobility mobility = MatchMobility.foot,
  MatchParams? params,
}) {
  if (sketch.isEmpty) return {};
  final p = params ?? MatchParams.forMobility(mobility);
  final sigma = sigmaForSketch(sketch, drawZoom, params: p);
  return tilesCovering(
    sketch,
    p.radiusFor(sigma) + 50,
    z: matchTileZoomFor(mobility, _sketchLength(sketch)),
  );
}

double _sketchLength(List<LatLng> sketch) {
  const distance = Distance();
  var total = 0.0;
  for (var i = 1; i < sketch.length; i++) {
    total += distance.as(LengthUnit.Meter, sketch[i - 1], sketch[i]);
  }
  return total;
}

/// Recale le tracé de [job]. Synchrone et sans état partagé : à lancer dans
/// un isolate pour ne pas figer l'interface.
MatchResult runMatchJob(MatchJob job) {
  final sketch = job.sketch;
  final params = job.params ?? MatchParams.forMobility(job.mobility);
  final sigma = sigmaForSketch(sketch, job.drawZoom, params: params);
  if (sketch.length < 2) {
    return MatchResult(
      sections: const [],
      stats: _stats(sigma: sigma, tiles: job.tiles.length),
    );
  }

  final projection = LocalProjection(sketch.first);
  final clock = Stopwatch()..start();

  // Tuiles → lignes.
  final builder = RoadGraphBuilder(job.mobility);
  var lines = 0;
  for (final entry in job.tiles.entries) {
    try {
      lines += addTileRoads(builder, entry.key, entry.value, projection);
    } on FormatException {
      // Tuile illisible (tronquée, encore compressée) : un trou de plus.
    } on RangeError {
      // Idem.
    }
  }
  final decodeMs = clock.elapsedMilliseconds;

  // Lignes → graphe.
  clock.reset();
  final graph = builder.build();
  final graphMs = clock.elapsedMilliseconds;

  // Recalage.
  clock.reset();
  final matcher = HmmMatcher(graph, sigma: sigma, params: params);
  final sketchXY = <double>[];
  for (final p in sketch) {
    final m = projection.project(p);
    sketchXY
      ..add(m.x)
      ..add(m.y);
  }
  final samples = matcher.resample(sketchXY);
  final chains = [
    for (final c in matcher.match(samples))
      // Une chaîne d'un seul point n'est pas une route.
      if (c.xy.length >= 4) c,
  ];
  final matchMs = clock.elapsedMilliseconds;

  // Chaînes → morceaux, avec le trait dessiné entre elles.
  final sections = <MatchedSection>[];
  var matchedLength = 0.0;
  var unmatchedLength = 0.0;
  LatLng toLatLng(double x, double y) => projection.unproject(x, y);

  void addUnmatched(List<double> xy) {
    if (xy.length < 4) return;
    unmatchedLength += _length(xy);
    sections.add(
      MatchedSection(
        matched: false,
        points: [
          for (var i = 0; i + 1 < xy.length; i += 2) toLatLng(xy[i], xy[i + 1]),
        ],
      ),
    );
  }

  var cursor = 0; // Prochain point du tracé à couvrir.
  List<double>? previousEnd;
  for (final chain in chains) {
    // Le trait dessiné jusqu'au début de cette chaîne.
    final gap = <double>[...?previousEnd];
    for (var i = cursor; i < chain.firstSample; i++) {
      gap.addAll([samples[i].x, samples[i].y]);
    }
    gap.addAll([chain.xy[0], chain.xy[1]]);
    addUnmatched(gap);

    matchedLength += _length(chain.xy);
    sections.add(
      MatchedSection(
        matched: true,
        points: [
          for (var i = 0; i + 1 < chain.xy.length; i += 2)
            toLatLng(chain.xy[i], chain.xy[i + 1]),
        ],
      ),
    );
    cursor = chain.lastSample + 1;
    previousEnd = [chain.xy[chain.xy.length - 2], chain.xy.last];
  }
  // Le trait dessiné après la dernière chaîne (ou tout, s'il n'y en a pas).
  final tail = <double>[...?previousEnd];
  for (var i = cursor; i < samples.length; i++) {
    tail.addAll([samples[i].x, samples[i].y]);
  }
  addUnmatched(tail);

  return MatchResult(
    sections: sections,
    stats: _stats(
      sigma: sigma,
      samples: samples.length,
      tiles: job.tiles.length,
      lines: lines,
      nodes: graph.nodeCount,
      edges: graph.edgeCount,
      searches: matcher.searches,
      matchedLength: matchedLength,
      unmatchedLength: unmatchedLength,
      decodeMs: decodeMs,
      graphMs: graphMs,
      matchMs: matchMs,
    ),
  );
}

MatchStats _stats({
  required double sigma,
  required int tiles,
  int samples = 0,
  int lines = 0,
  int nodes = 0,
  int edges = 0,
  int searches = 0,
  double matchedLength = 0,
  double unmatchedLength = 0,
  int decodeMs = 0,
  int graphMs = 0,
  int matchMs = 0,
}) => MatchStats(
  sigma: sigma,
  samples: samples,
  tiles: tiles,
  lines: lines,
  nodes: nodes,
  edges: edges,
  searches: searches,
  matchedLength: matchedLength,
  unmatchedLength: unmatchedLength,
  decodeMs: decodeMs,
  graphMs: graphMs,
  matchMs: matchMs,
);

double _length(List<double> xy) {
  var total = 0.0;
  for (var i = 2; i + 1 < xy.length; i += 2) {
    final dx = xy[i] - xy[i - 2];
    final dy = xy[i + 1] - xy[i - 1];
    total += math.sqrt(dx * dx + dy * dy);
  }
  return total;
}

/// Pour les tests et les outils : un graphe construit directement depuis des
/// tuiles, dans une projection donnée.
RoadGraph buildGraphFromTiles(
  Map<TileId, Uint8List> tiles,
  LocalProjection projection,
  MatchMobility mobility,
) {
  final builder = RoadGraphBuilder(mobility);
  for (final entry in tiles.entries) {
    addTileRoads(builder, entry.key, entry.value, projection);
  }
  return builder.build();
}
