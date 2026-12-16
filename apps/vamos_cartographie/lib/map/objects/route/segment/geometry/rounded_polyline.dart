// objects/segment/geometry/rounded_polyline.dart
import 'dart:math' as math;
import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';

/// Chemin passant par les sommets de [segments], chaque angle remplacé par
/// un raccord tangent aux deux côtés. Les portions droites restent droites.
///
/// [radius] est en unités monde : le virage garde donc une taille constante
/// par rapport au tracé, pas à l'écran.
Path roundedPolylinePath(
  List<WorldSegment> segments, {
  required double radius,
}) {
  final pts = _vertices(segments);
  if (pts.isEmpty) return Path();
  // Simplifiée selon le zoom à la peinture (`LodPath`) : l'arrondi se refait
  // sur les sommets gardés.
  return LodPath.polylines(
    [pts],
    build: (points, kept, tolerance) =>
        _rounded(points, kept, radius, tolerance),
  );
}

/// Les points du chemin arrondi qui relie les sommets [kept] de [pts].
///
/// Un angle n'est jamais arrondi plus que ses côtés d'ORIGINE ne le
/// permettent : sur une trace dense dont on a écarté des sommets, les côtés
/// gardés sont longs, et un raccord à leur mi-longueur couperait le virage.
/// Quand rien n'est écarté, c'est l'arrondi d'avant.
///
/// Chaque raccord est aplati en segments, à moins de [tolerance] (unités
/// monde) de la courbe.
List<Offset> _rounded(
  List<Offset> pts,
  List<int> kept,
  double radius,
  double tolerance,
) {
  final out = [pts[kept.first]];
  if (kept.length == 1) return out;

  for (var k = 1; k < kept.length - 1; k++) {
    final i = kept[k];
    final a = pts[kept[k - 1]];
    final b = pts[i];
    final c = pts[kept[k + 1]];

    final v1 = a - b;
    final v2 = c - b;
    final l1 = v1.distance;
    final l2 = v2.distance;

    // Jamais plus de la moitié du côté le plus court : deux virages voisins
    // ne peuvent pas empiéter l'un sur l'autre, même sur un zigzag serré.
    final original = math.min(
      (pts[i - 1] - b).distance,
      (pts[i + 1] - b).distance,
    );
    final d = math.min(radius, math.min(original, math.min(l1, l2)) / 2);

    final p1 = b + v1 * (d / l1);
    final p2 = b + v2 * (d / l2);

    out.add(p1);
    // Point de contrôle sur le sommet : la quadratique est tangente aux
    // deux côtés, et ne dépasse jamais le triangle p1-b-p2.
    _addQuadratic(out, p1, b, p2, tolerance);
  }

  out.add(pts[kept.last]);
  return out;
}

/// Ajoute la quadratique [p0]-[c]-[p2] aplatie, sans [p0]. Sa flèche (écart
/// maximal à la corde) vaut `|p0 - 2c + p2| / 4` ; n segments la divisent
/// par n² : on en prend juste assez pour passer sous [tolerance].
void _addQuadratic(
  List<Offset> out,
  Offset p0,
  Offset c,
  Offset p2,
  double tolerance,
) {
  final sag = (p0 - c * 2 + p2).distance / 4;
  final n = math.sqrt(sag / tolerance).ceil().clamp(1, 16);
  for (var k = 1; k <= n; k++) {
    final t = k / n;
    final u = 1 - t;
    out.add(p0 * (u * u) + c * (2 * u * t) + p2 * (t * t));
  }
}

/// Sommets de la polyligne, doublons consécutifs écartés : un sommet
/// dupliqué donnerait une division par zéro dans le calcul du raccord.
List<Offset> _vertices(List<WorldSegment> segments) {
  final out = <Offset>[];
  for (final s in segments) {
    final a = s.$1.value;
    final b = s.$2.value;
    if (out.isEmpty || (a - out.last).distance > 1e-9) out.add(a);
    if ((b - out.last).distance > 1e-9) out.add(b);
  }
  return out;
}
