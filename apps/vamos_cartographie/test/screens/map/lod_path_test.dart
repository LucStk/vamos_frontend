import 'dart:math' as math;
import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:map_canvas/map_canvas.dart';
// ignore: implementation_imports
import 'package:map_canvas/src/render/paint_path.dart' show dashPolylines;
import 'package:vamos_cartographie/screens/map/objects/route/segment/geometry/rounded_polyline.dart';

/// Distance de [p] à la polyligne [line].
double _distanceTo(Offset p, List<Offset> line) {
  var best = double.infinity;
  for (var i = 0; i < line.length - 1; i++) {
    final a = line[i];
    final ab = line[i + 1] - a;
    final len2 = ab.distanceSquared;
    final t = len2 == 0
        ? 0.0
        : (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2).clamp(0.0, 1.0);
    best = math.min(best, (p - (a + ab * t)).distance);
  }
  return best;
}

void main() {
  group('simplifiedIndices', () {
    test('garde les bouts et écarte les sommets alignés', () {
      final line = [for (var i = 0; i <= 10; i++) Offset(i.toDouble(), 0)];
      expect(simplifiedIndices(line, 0.1), [0, 10]);
    });

    test('aucun sommet écarté à plus de la tolérance', () {
      final rnd = math.Random(7);
      var y = 0.0;
      final line = [
        for (var i = 0; i < 2000; i++)
          Offset(i * 0.01, y += (rnd.nextDouble() - 0.5) * 0.02),
      ];
      const tolerance = 0.05;
      final kept = simplifiedIndices(line, tolerance);
      final simplified = [for (final i in kept) line[i]];

      expect(kept.first, 0);
      expect(kept.last, line.length - 1);
      expect(kept.length, lessThan(line.length ~/ 4));
      for (final p in line) {
        expect(_distanceTo(p, simplified), lessThanOrEqualTo(tolerance));
      }
    });

    test('deux sommets ou moins : tous gardés', () {
      expect(simplifiedIndices(const [Offset.zero], 1), [0]);
      expect(simplifiedIndices(const [Offset.zero, Offset(1, 1)], 1), [0, 1]);
    });
  });

  group('polylineRuns', () {
    test('relie les segments bout à bout, coupe aux ruptures', () {
      const a = Offset(0, 0), b = Offset(1, 0), c = Offset(2, 0);
      const d = Offset(5, 5), e = Offset(6, 5);
      expect(polylineRuns([(a, b), (b, c), (d, e)]), [
        [a, b, c],
        [d, e],
      ]);
    });
  });

  group('LodPath', () {
    // Une trace dense : un sommet tous les 1e-5 unités monde (≈ 10 m).
    final dense = [
      for (var i = 0; i <= 5000; i++)
        Offset(100 + i * 1e-5, 100 + math.sin(i / 300) * 1e-3),
    ];

    test('le tracé complet porte ses niveaux de détail', () {
      final full = LodPath.polylines([dense]);
      expect(LodPath.of(full), isNotNull);
      expect(LodPath.of(Path()), isNull);
    });

    test('même palier, même tracé ; peu de zoom, peu de sommets', () {
      final lod = LodPath.of(LodPath.polylines([dense]))!;
      final z10 = math.pow(2, 10).toDouble();
      expect(identical(lod.at(z10), lod.at(z10 * 1.5)), isTrue);
      expect(identical(lod.at(z10), lod.at(z10 * 2)), isFalse);

      // Mêmes bornes, à moins d'un demi-pixel près.
      final full = LodPath.polylines([dense]).getBounds();
      final coarse = lod.at(z10).path.getBounds();
      expect((coarse.top - full.top).abs() * z10, lessThan(0.5));
      expect((coarse.bottom - full.bottom).abs() * z10, lessThan(0.5));
    });

    test('roundedPolylinePath : niveaux de détail attachés', () {
      final segments = <WorldSegment>[
        for (var i = 0; i < dense.length - 1; i++)
          (WorldOffset(dense[i]), WorldOffset(dense[i + 1])),
      ];
      final path = roundedPolylinePath(segments, radius: 12);
      final lod = LodPath.of(path);
      expect(lod, isNotNull);
      final coarse = lod!.at(math.pow(2, 12).toDouble()).path.getBounds();
      final full = path.getBounds();
      expect((coarse.left - full.left).abs(), lessThan(1e-9));
      expect((coarse.right - full.right).abs(), lessThan(1e-9));
    });
  });

  group('dashPolylines', () {
    /// Les morceaux tracés : (début, fin) de chaque contour.
    List<(Offset, Offset)> dashes(Path path) => [
      for (final m in path.computeMetrics())
        if (m.length > 0)
          (
            m.getTangentForOffset(0)!.position,
            m.getTangentForOffset(m.length)!.position,
          ),
    ];

    test('tirets réguliers, le motif continue à travers les sommets', () {
      final out = dashPolylines(
        [
          const [Offset(0, 0), Offset(7, 0), Offset(20, 0)],
        ],
        [4, 2],
      );
      expect(dashes(out), const [
        (Offset(0, 0), Offset(4, 0)),
        (Offset(6, 0), Offset(10, 0)),
        (Offset(12, 0), Offset(16, 0)),
        (Offset(18, 0), Offset(20, 0)),
      ]);
    });

    test('un tiret qui passe un coin le suit', () {
      final out = dashPolylines(
        [
          const [Offset(0, 0), Offset(3, 0), Offset(3, 10)],
        ],
        [5, 5],
      );
      final metrics = out.computeMetrics().toList();
      expect(metrics.first.length, closeTo(5, 1e-9));
    });

    test('motif inutilisable : la polyligne pleine', () {
      final out = dashPolylines(
        [
          const [Offset(0, 0), Offset(10, 0)],
        ],
        [0, 0],
      );
      expect(dashes(out), const [(Offset(0, 0), Offset(10, 0))]);
    });
  });
}
