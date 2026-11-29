import 'package:latlong2/latlong.dart';

/// Un morceau du résultat : recalé sur des voies, ou non (là où le réseau
/// manque ou s'éloigne trop du dessin : on garde le trait dessiné).
class MatchedSection {
  const MatchedSection({required this.matched, required this.points});

  final bool matched;
  final List<LatLng> points;
}

/// Le tracé recalé, et de quoi juger le calcul.
class MatchResult {
  const MatchResult({
    required this.sections,
    required this.stats,
  });

  /// Dans l'ordre du dessin ; recalés et non recalés alternent.
  final List<MatchedSection> sections;

  final MatchStats stats;

  /// Tout le tracé, d'un seul tenant.
  List<LatLng> get path {
    final out = <LatLng>[];
    for (final s in sections) {
      for (final p in s.points) {
        if (out.isNotEmpty &&
            out.last.latitude == p.latitude &&
            out.last.longitude == p.longitude) {
          continue;
        }
        out.add(p);
      }
    }
    return out;
  }

  bool get isFullyMatched =>
      sections.isNotEmpty && sections.every((s) => s.matched);
}

class MatchStats {
  const MatchStats({
    required this.sigma,
    required this.samples,
    required this.tiles,
    required this.lines,
    required this.nodes,
    required this.edges,
    required this.searches,
    required this.matchedLength,
    required this.unmatchedLength,
    required this.decodeMs,
    required this.graphMs,
    required this.matchMs,
  });

  /// σ retenu (m).
  final double sigma;

  /// Points du tracé rééchantillonné.
  final int samples;

  final int tiles;
  final int lines;
  final int nodes;
  final int edges;

  /// Recherches de plus court chemin lancées.
  final int searches;

  final double matchedLength;
  final double unmatchedLength;

  final int decodeMs;
  final int graphMs;
  final int matchMs;

  @override
  String toString() =>
      'σ=${sigma.toStringAsFixed(0)} m, $samples points, $tiles tuiles, '
      '$lines lignes → $nodes nœuds / $edges arêtes, $searches recherches ; '
      'recalé ${matchedLength.toStringAsFixed(0)} m, '
      'non recalé ${unmatchedLength.toStringAsFixed(0)} m ; '
      'décodage+graphe ${decodeMs + graphMs} ms, recalage $matchMs ms';
}
