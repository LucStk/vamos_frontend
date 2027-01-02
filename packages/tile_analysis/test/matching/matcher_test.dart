import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:tile_analysis/matching.dart';
import 'package:test/test.dart';

import 'support/mvt_encoder.dart';

const _minor = RoadAttributes(roadClass: 'minor');

/// Un quartier en damier : rues tous les 100 m, de 0 à 500 m.
RoadGraph _grid({MatchMobility mobility = MatchMobility.foot}) {
  final b = RoadGraphBuilder(mobility);
  for (var k = 0; k <= 5; k++) {
    final c = k * 100.0;
    b
      ..addLine([0, c, 500, c], _minor)
      ..addLine([c, 0, c, 500], _minor);
  }
  return b.build();
}

/// Distance d'un point à la rue du damier la plus proche.
double _offGrid(double x, double y) {
  double toLine(double v) => (v - (v / 100).round() * 100).abs();
  return math.min(toLine(x), toLine(y));
}

/// Un tracé dessiné de façon imprécise : les points de [path], tous les 10 m,
/// écartés de ±[noise] mètres (bruit déterministe).
List<double> _sketch(List<double> path, double noise) {
  final out = <double>[];
  var k = 0;
  for (var i = 2; i + 1 < path.length; i += 2) {
    final ax = path[i - 2], ay = path[i - 1];
    final bx = path[i], by = path[i + 1];
    final len = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
    final n = (len / 10).ceil();
    for (var s = 0; s < n; s++) {
      final t = s / n;
      final wobble = noise * math.sin(k * 1.7);
      final wobble2 = noise * math.cos(k * 2.3);
      out.addAll([ax + (bx - ax) * t + wobble, ay + (by - ay) * t + wobble2]);
      k++;
    }
  }
  out.addAll([path[path.length - 2], path.last]);
  return out;
}

double _length(List<double> xy) {
  var total = 0.0;
  for (var i = 2; i + 1 < xy.length; i += 2) {
    total += math.sqrt(
      math.pow(xy[i] - xy[i - 2], 2) + math.pow(xy[i + 1] - xy[i - 1], 2),
    );
  }
  return total;
}

void main() {
  group('HmmMatcher', () {
    test('un sens unique ne fait pas parcourir tout le réseau', () {
      const oneway = RoadAttributes(roadClass: 'minor', oneway: 1);
      final b = RoadGraphBuilder(MatchMobility.car);
      for (var k = 0; k <= 250; k++) {
        final c = k * 100.0;
        b
          ..addLine([0, c, 25000, c], oneway)
          ..addLine([c, 0, c, 25000], oneway);
      }
      final m = HmmMatcher(b.build(), sigma: 25);
      final samples = m.resample([0, 100, 20000, 100, 20000, 20000]);
      final clock = Stopwatch()..start();
      expect(m.match(samples), hasLength(1));
      // ~0,1 s ; plus de 5 s quand la recherche n'était pas bornée.
      expect(clock.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('suit les rues d\'un damier malgré un dessin imprécis', () {
      final g = _grid();
      final m = HmmMatcher(g, sigma: 25);
      // Vers l'est sur la rue y = 100, puis vers le nord sur la rue x = 300.
      final drawn = _sketch([0, 100, 300, 100, 300, 400], 15);
      final chains = m.match(m.resample(drawn));

      expect(chains, hasLength(1));
      final xy = chains.single.xy;
      for (var i = 0; i + 1 < xy.length; i += 2) {
        expect(
          _offGrid(xy[i], xy[i + 1]),
          lessThan(0.5),
          reason: 'point (${xy[i]}, ${xy[i + 1]}) hors des rues',
        );
      }
      // La route passe par le coin (300, 100) et fait ~600 m.
      expect(_length(xy), closeTo(600, 40));
      var nearCorner = false;
      for (var i = 0; i + 1 < xy.length; i += 2) {
        if ((xy[i] - 300).abs() < 1 && (xy[i + 1] - 100).abs() < 1) {
          nearCorner = true;
        }
      }
      expect(nearCorner, isTrue);
    });

    test('choisit la bonne de deux rues parallèles', () {
      final b = RoadGraphBuilder(MatchMobility.foot)
        ..addLine([0, 0, 400, 0], _minor)
        ..addLine([0, 40, 400, 40], _minor);
      final m = HmmMatcher(b.build(), sigma: 10);
      final chains = m.match(m.resample(_sketch([0, 8, 400, 8], 3)));
      expect(chains, hasLength(1));
      final xy = chains.single.xy;
      for (var i = 1; i < xy.length; i += 2) {
        expect(xy[i], closeTo(0, 0.5));
      }
    });

    test('coupe là où le réseau manque', () {
      final b = RoadGraphBuilder(MatchMobility.foot)
        ..addLine([0, 0, 200, 0], _minor)
        ..addLine([600, 0, 800, 0], _minor);
      final m = HmmMatcher(b.build(), sigma: 20);
      final chains = m.match(m.resample(_sketch([0, 0, 800, 0], 2)));
      expect(chains, hasLength(2));
      expect(chains.first.xy.first, closeTo(0, 25));
      expect(chains.last.xy[chains.last.xy.length - 2], closeTo(800, 25));
    });

    test('respecte un sens unique en voiture', () {
      // Une rue à sens unique vers l'ouest (de 300 à 0), et un détour à
      // double sens par le nord : en voiture vers l'est, il faut le détour.
      final b = RoadGraphBuilder(MatchMobility.car)
        ..addLine([
          300,
          0,
          0,
          0,
        ], const RoadAttributes(roadClass: 'minor', oneway: 1))
        ..addLine([0, 0, 0, 60, 300, 60, 300, 0], _minor);
      final m = HmmMatcher(b.build(), sigma: 30);
      final chains = m.match(m.resample(_sketch([0, 0, 300, 0], 3)));
      expect(chains, isNotEmpty);
      final xy = chains.first.xy;
      // La route emprunte le détour (y = 60) plutôt que la rue interdite.
      var usesDetour = false;
      for (var i = 1; i < xy.length; i += 2) {
        if (xy[i] > 50) usesDetour = true;
      }
      expect(usesDetour, isTrue);
    });
  });

  group('mobilités', () {
    /// Un dessin qui ondule autour de [path] (amplitude [amp] m).
    List<double> wobble(List<double> path, double amp, {double step = 50}) {
      final out = <double>[];
      var u = 0.0;
      for (var i = 2; i + 1 < path.length; i += 2) {
        final ax = path[i - 2], ay = path[i - 1];
        final bx = path[i], by = path[i + 1];
        final len = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
        final n = math.max(1, (len / step).floor());
        for (var k = 0; k < n; k++) {
          final t = k / n;
          out.addAll([
            ax + (bx - ax) * t,
            ay + (by - ay) * t + amp * math.sin(u / 3000),
          ]);
          u += step;
        }
      }
      return out..addAll([path[path.length - 2], path.last]);
    }

    test('train : suit la bifurcation, ignore la route plus proche', () {
      final b = RoadGraphBuilder(MatchMobility.train)
        ..addLine([0, 0, 20000, 0], const RoadAttributes(roadClass: 'rail'))
        ..addLine([20000, 0, 40000, 0], const RoadAttributes(roadClass: 'rail'))
        ..addLine([
          20000,
          0,
          30000,
          2500,
          40000,
          6000,
        ], const RoadAttributes(roadClass: 'rail'))
        ..addLine([
          0,
          300,
          40000,
          300,
        ], const RoadAttributes(roadClass: 'primary'));
      final m = HmmMatcher(
        b.build(),
        sigma: 1500,
        params: MatchParams.forMobility(MatchMobility.train),
      );
      final chains = m.match(
        m.resample(wobble([0, 700, 20000, 700, 30000, 3200, 40000, 6700], 400)),
      );
      expect(chains, hasLength(1));
      final xy = chains.single.xy;
      for (var i = 1; i < xy.length; i += 2) {
        expect((xy[i] - 300).abs(), greaterThan(1), reason: 'sur la route');
      }
      expect(xy.last, closeTo(6000, 200));
    });

    test('voiture : prend le ferry vers l\'île', () {
      final b = RoadGraphBuilder(MatchMobility.car)
        ..addLine([0, 0, 1000, 0], _minor)
        ..addLine([1000, 0, 5000, 0], const RoadAttributes(roadClass: 'ferry'))
        ..addLine([5000, 0, 6000, 0], _minor);
      final m = HmmMatcher(b.build(), sigma: 30);
      final chains = m.match(
        m.resample(wobble([0, 10, 6000, 10], 10, step: 20)),
      );
      expect(chains, hasLength(1));
      expect(_length(chains.single.xy), closeTo(6000, 60));
    });

    test('bateau : les ferries seulement', () {
      final b = RoadGraphBuilder(MatchMobility.boat)
        ..addLine([0, 0, 30000, 0], const RoadAttributes(roadClass: 'ferry'))
        ..addLine([
          0,
          -200,
          30000,
          -200,
        ], const RoadAttributes(roadClass: 'primary'));
      final g = b.build();
      expect(g.edgeCount, 1);
      final params = MatchParams.forMobility(MatchMobility.boat);
      final near = HmmMatcher(g, sigma: 1000, params: params);
      final chains = near.match(
        near.resample(wobble([0, 500, 30000, 500], 300)),
      );
      expect(chains, hasLength(1));
      // Loin de toute ligne : rien à suivre, le dessin reste.
      final far = HmmMatcher(g, sigma: 1000, params: params);
      expect(
        far.match(far.resample(wobble([0, 20000, 30000, 20000], 300))),
        isEmpty,
      );
    });

    test('bus : préfère le couloir de bus', () {
      final b = RoadGraphBuilder(MatchMobility.bus)
        ..addLine([0, 0, 1000, 0], _minor)
        ..addLine([0, 30, 1000, 30], const RoadAttributes(roadClass: 'busway'))
        ..addLine([0, 0, 0, 30], _minor)
        ..addLine([1000, 0, 1000, 30], _minor);
      final m = HmmMatcher(b.build(), sigma: 25);
      final xy = m
          .match(m.resample(wobble([0, 15, 1000, 15], 3, step: 10)))
          .single
          .xy;
      for (var i = 0; i + 1 < xy.length; i += 2) {
        if (xy[i] > 200 && xy[i] < 800) expect(xy[i + 1], closeTo(30, 1));
      }
    });

    test('zoom des tuiles selon la mobilité', () {
      expect(matchTileZoomFor(MatchMobility.bike, 100000), 14);
      expect(matchTileZoomFor(MatchMobility.train, 5000), 14);
      expect(matchTileZoomFor(MatchMobility.train, 200000), 12);
      expect(matchTileZoomFor(MatchMobility.boat, 1000), 12);
    });
  });

  group('runMatchJob', () {
    test('de la tuile au tracé recalé', () {
      // Une tuile z14 en Lyon, avec une rue en L.
      const tile = TileId(14, 8412, 5844);
      final bytes = encodeTile([
        const TestLayer('transportation', [
          TestFeature(
            type: 2,
            parts: [
              [500, 2000, 3000, 2000, 3000, 500],
            ],
            properties: {'class': 'minor'},
          ),
        ]),
      ]);
      // Le tracé suit la rue, avec un léger écart.
      LatLng at(double px, double py) => tilePointToLatLng(tile, px, py, 4096);
      final sketch = [
        for (var px = 520.0; px <= 3000; px += 120) at(px, 1990),
        for (var py = 1880.0; py >= 520; py -= 120) at(3010, py),
      ];

      final result = runMatchJob(
        MatchJob(
          sketch: sketch,
          drawZoom: 16,
          mobility: MatchMobility.foot,
          tiles: {tile: bytes},
        ),
      );

      expect(result.isFullyMatched, isTrue, reason: '${result.stats}');
      expect(result.stats.edges, greaterThan(0));
      // Chaque point recalé est sur la rue (à moins de 1 m).
      final proj = LocalProjection(sketch.first);
      final road = [
        for (final p in [at(500, 2000), at(3000, 2000), at(3000, 500)])
          proj.project(p),
      ];
      for (final p in result.path) {
        final m = proj.project(p);
        final d1 = projectOnSegment(
          m.x,
          m.y,
          road[0].x,
          road[0].y,
          road[1].x,
          road[1].y,
        ).distance;
        final d2 = projectOnSegment(
          m.x,
          m.y,
          road[1].x,
          road[1].y,
          road[2].x,
          road[2].y,
        ).distance;
        expect(math.min(d1, d2), lessThan(1));
      }
    });

    test('les tuiles à charger couvrent le tracé', () {
      final sketch = [const LatLng(45.764, 4.8357), const LatLng(45.77, 4.85)];
      final tiles = tilesFor(sketch, 14);
      for (final p in sketch) {
        expect(tiles, contains(tileOf(p, kMatchTileZoom)));
      }
    });

    test('un tracé sans tuile reste tel quel', () {
      final result = runMatchJob(
        const MatchJob(
          sketch: [LatLng(45.764, 4.8357), LatLng(45.765, 4.84)],
          drawZoom: 15,
          mobility: MatchMobility.bike,
          tiles: {},
        ),
      );
      expect(result.sections, hasLength(1));
      expect(result.sections.single.matched, isFalse);
    });
  });
}
