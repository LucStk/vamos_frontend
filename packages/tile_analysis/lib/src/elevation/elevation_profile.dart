import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Le profil d'altitude d'un tracé, lissé.
class ElevationProfileResult {
  const ElevationProfileResult({
    required this.distancesM,
    required this.elevationsM,
    required this.ascentM,
    required this.descentM,
    required this.minElevationM,
    required this.maxElevationM,
    required this.lengthM,
    required this.coverage,
  });

  /// Distance depuis le début du tracé de chaque altitude, en mètres.
  final List<double> distancesM;

  /// Altitudes lissées, une par élément de [distancesM].
  final List<double> elevationsM;

  final double ascentM;
  final double descentM;
  final double minElevationM;
  final double maxElevationM;
  final double lengthM;

  /// Part des altitudes vraiment lues (0 à 1) : le reste, faute de tuile, est
  /// interpolé entre ses voisins.
  final double coverage;
}

/// Le profil de [points] : une altitude tous les [stepM] mètres, lue par
/// [elevationAt] (NaN : inconnue), lissée par une moyenne glissante de
/// [smoothingM] mètres ; le dénivelé ne compte que les variations d'au moins
/// [thresholdM] mètres.
///
/// Null si le tracé fait moins de deux points ou si aucune altitude n'est
/// connue.
ElevationProfileResult? elevationProfileOf(
  List<LatLng> points,
  double Function(LatLng) elevationAt, {
  double stepM = 25,
  double smoothingM = 100,
  double thresholdM = 2,
}) {
  if (points.length < 2) return null;
  final samples = resampleByDistance(points, stepM);
  final distances = [for (final s in samples) s.distanceM];
  final raw = [for (final s in samples) elevationAt(s.point)];

  final known = raw.where((h) => !h.isNaN).length;
  if (known == 0) return null;
  _fillGaps(raw, distances);

  final halfWindow = math.max(0, (smoothingM / 2 / stepM).round());
  final smooth = movingAverage(raw, halfWindow);
  final (ascent, descent) = cumulativeClimb(smooth, thresholdM);

  return ElevationProfileResult(
    distancesM: distances,
    elevationsM: smooth,
    ascentM: ascent,
    descentM: descent,
    minElevationM: smooth.reduce(math.min),
    maxElevationM: smooth.reduce(math.max),
    lengthM: distances.last,
    coverage: known / raw.length,
  );
}

/// Un point tous les [stepM] mètres le long de [points], le premier et le
/// dernier compris, avec sa distance depuis le début.
List<({LatLng point, double distanceM})> resampleByDistance(
  List<LatLng> points,
  double stepM,
) {
  const distance = Distance(roundResult: false);
  final out = <({LatLng point, double distanceM})>[
    (point: points.first, distanceM: 0),
  ];
  var travelled = 0.0; // Au début du segment courant.
  var next = stepM; // Distance du prochain échantillon.
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final d = distance.distance(a, b);
    while (next < travelled + d) {
      final t = (next - travelled) / d;
      out.add((
        point: LatLng(
          a.latitude + (b.latitude - a.latitude) * t,
          a.longitude + (b.longitude - a.longitude) * t,
        ),
        distanceM: next,
      ));
      next += stepM;
    }
    travelled += d;
  }
  if (travelled > out.last.distanceM) {
    out.add((point: points.last, distanceM: travelled));
  }
  return out;
}

/// Moyenne glissante centrée sur 2 × [halfWindow] + 1 valeurs (moins aux
/// bords).
List<double> movingAverage(List<double> values, int halfWindow) {
  if (halfWindow == 0) return List.of(values);
  final n = values.length;
  final prefix = List<double>.filled(n + 1, 0);
  for (var i = 0; i < n; i++) {
    prefix[i + 1] = prefix[i] + values[i];
  }
  return [
    for (var i = 0; i < n; i++)
      () {
        final lo = math.max(0, i - halfWindow);
        final hi = math.min(n - 1, i + halfWindow);
        return (prefix[hi + 1] - prefix[lo]) / (hi - lo + 1);
      }(),
  ];
}

/// Dénivelés positif et négatif de [elevations] : une montée ne compte
/// qu'une fois qu'elle dépasse [thresholdM] depuis le dernier point bas (et
/// de même pour une descente), si bien que les petites oscillations restantes
/// s'annulent au lieu de s'additionner.
(double, double) cumulativeClimb(List<double> elevations, double thresholdM) {
  var ascent = 0.0;
  var descent = 0.0;
  var reference = elevations.first;
  for (final h in elevations.skip(1)) {
    final delta = h - reference;
    if (delta >= thresholdM) {
      ascent += delta;
      reference = h;
    } else if (delta <= -thresholdM) {
      descent -= delta;
      reference = h;
    }
  }
  // Le reste sous le seuil, en fin de tracé, compte aussi : sinon une montée
  // régulière de 1,9 m perdrait tout.
  final rest = elevations.last - reference;
  if (rest > 0) ascent += rest;
  if (rest < 0) descent -= rest;
  return (ascent, descent);
}

/// Remplace les NaN de [values] par une interpolation linéaire entre leurs
/// voisins connus (le plus proche aux extrémités). Au moins une valeur doit
/// être connue.
void _fillGaps(List<double> values, List<double> distances) {
  int? previous;
  for (var i = 0; i < values.length; i++) {
    if (values[i].isNaN) continue;
    if (previous == null) {
      for (var k = 0; k < i; k++) {
        values[k] = values[i];
      }
    } else if (i - previous > 1) {
      final d0 = distances[previous];
      final span = distances[i] - d0;
      for (var k = previous + 1; k < i; k++) {
        final t = span == 0 ? 0 : (distances[k] - d0) / span;
        values[k] = values[previous] + (values[i] - values[previous]) * t;
      }
    }
    previous = i;
  }
  for (var k = previous! + 1; k < values.length; k++) {
    values[k] = values[previous];
  }
}
