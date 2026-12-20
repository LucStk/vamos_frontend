import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// [point] posé sur [line], à un raccord (≈ 30 m près) : sa projection et
/// sa position (index du sommet, plus la fraction de l'arête suivante).
/// Null s'il n'y est pas.
({LatLng point, double position})? junctionOn(List<LatLng> line, LatLng point) {
  ({double d, int edge, double t})? best;
  for (var i = 0; i + 1 < line.length; i++) {
    final (t, d) = projectOnSegment(point, line[i], line[i + 1]);
    if (best == null || d < best.d) best = (d: d, edge: i, t: t);
  }
  if (best == null || best.d > joinDistance) return null;
  final a = line[best.edge];
  final b = line[best.edge + 1];
  return (
    point: LatLng(
      a.latitude + (b.latitude - a.latitude) * best.t,
      a.longitude + (b.longitude - a.longitude) * best.t,
    ),
    position: best.edge + best.t,
  );
}

/// ≈ 30 m : deux calques se suivent (`JOIN_DISTANCE` au serveur).
const joinDistance = 2.7e-4;

/// Position (0 → 1) et distance de [p] projeté sur le segment [a]–[b].
(double, double) projectOnSegment(LatLng p, LatLng a, LatLng b) {
  final k = math.cos((a.latitude + b.latitude) / 2 * math.pi / 180);
  final dx = (b.longitude - a.longitude) * k;
  final dy = b.latitude - a.latitude;
  final px = (p.longitude - a.longitude) * k;
  final py = p.latitude - a.latitude;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) return (0, math.sqrt(px * px + py * py));
  final t = ((px * dx + py * dy) / len2).clamp(0.0, 1.0);
  final ex = px - t * dx;
  final ey = py - t * dy;
  return (t, math.sqrt(ex * ex + ey * ey));
}
