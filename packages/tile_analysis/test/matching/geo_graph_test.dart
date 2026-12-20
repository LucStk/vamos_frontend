import 'package:latlong2/latlong.dart';
import 'package:tile_analysis/matching.dart';
import 'package:test/test.dart';

const _minor = RoadAttributes(roadClass: 'minor');

RoadGraph _graph(
  List<(List<double>, RoadAttributes)> lines, {
  MatchMobility mobility = MatchMobility.foot,
}) {
  final b = RoadGraphBuilder(mobility);
  for (final (xy, a) in lines) {
    b.addLine(xy, a);
  }
  return b.build();
}

void main() {
  group('tuiles', () {
    test('tuile z14 d\'un point', () {
      expect(
        tileOf(const LatLng(48.8566, 2.3522), 14),
        const TileId(14, 8299, 5636),
      );
      expect(
        tileOf(const LatLng(45.764, 4.8357), 14),
        const TileId(14, 8412, 5844),
      );
    });

    test('coin d\'une tuile', () {
      final p = tilePointToLatLng(const TileId(14, 8298, 5636), 0, 0, 4096);
      expect(p.latitude, closeTo(48.864714, 1e-5));
      expect(p.longitude, closeTo(2.329101, 1e-5));
      final q = tilePointToLatLng(
        const TileId(14, 8298, 5636),
        4096,
        4096,
        4096,
      );
      expect(q.latitude, closeTo(48.850258, 1e-5));
      expect(q.longitude, closeTo(2.351074, 1e-5));
    });

    test('mètres par pixel', () {
      expect(metersPerPixel(0, 0), closeTo(156543.03, 0.01));
      expect(metersPerPixel(14, 0), closeTo(9.5546, 1e-3));
    });

    test('les tuiles couvrent le tracé et sa marge', () {
      const a = LatLng(48.8566, 2.3522);
      const b = LatLng(48.8566, 2.40);
      final tiles = tilesCovering([a, b], 300);
      expect(tiles, contains(tileOf(a, 14)));
      expect(tiles, contains(tileOf(b, 14)));
      // ~3,5 km d'est en ouest : 3 tuiles de large au moins.
      expect(tiles.length, greaterThanOrEqualTo(3));
    });

    test('projection locale aller-retour', () {
      final proj = LocalProjection(const LatLng(45.76, 4.83));
      final m = proj.project(const LatLng(45.77, 4.85));
      final back = proj.unproject(m.x, m.y);
      expect(back.latitude, closeTo(45.77, 1e-9));
      expect(back.longitude, closeTo(4.85, 1e-9));
      // 0,01° de latitude ≈ 1112 m.
      expect(m.y, closeTo(1112, 2));
    });
  });

  group('clipLineToBox', () {
    test('coupe une ligne qui sort et rentre', () {
      final pieces = clipLineToBox(
        [-10, 5, 10, 5, 10, 20, 5, 20, 5, 5],
        0,
        0,
        15,
        15,
      );
      expect(pieces, hasLength(2));
      expect(pieces[0], [0.0, 5.0, 10.0, 5.0, 10.0, 15.0]);
      expect(pieces[1], [5.0, 15.0, 5.0, 5.0]);
    });

    test('garde une ligne entièrement dedans', () {
      expect(clipLineToBox([1, 1, 2, 2], 0, 0, 10, 10), [
        [1.0, 1.0, 2.0, 2.0],
      ]);
    });
  });

  group('RoadGraphBuilder', () {
    test('deux voies qui se croisent au même niveau : un carrefour', () {
      final g = _graph([
        ([-100, 0, 100, 0], _minor),
        ([0, -100, 0, 100], _minor),
      ]);
      expect(g.nodeCount, 5);
      expect(g.edgeCount, 4);
    });

    test('un pont au-dessus d\'une route : pas de carrefour', () {
      final g = _graph([
        ([-100, 0, 100, 0], _minor),
        ([0, -100, 0, 100], const RoadAttributes(roadClass: 'minor', level: 1)),
      ]);
      expect(g.nodeCount, 4);
      expect(g.edgeCount, 2);
    });

    test('une voie qui finit sur une autre : un carrefour en T', () {
      final g = _graph([
        ([-100, 0, 100, 0], _minor),
        ([0, 1, 0, 100], _minor),
      ]);
      expect(g.nodeCount, 4);
      expect(g.edgeCount, 3);
    });

    test('deux moitiés coupées au bord d\'une tuile se rejoignent', () {
      final g = _graph([
        ([0, 0, 50, 0], _minor),
        ([50, 0.4, 100, 0], _minor),
      ]);
      expect(g.nodeCount, 3);
      expect(g.edgeCount, 2);
    });

    test('sens unique en voiture : une seule direction', () {
      final g = _graph([
        ([0, 0, 100, 0], const RoadAttributes(roadClass: 'minor', oneway: 1)),
      ], mobility: MatchMobility.car);
      expect(g.edgeCount, 1);
      final from = g.edgeFrom[0];
      final to = g.edgeTo[0];
      expect(g.adjStart[from + 1] - g.adjStart[from], 1);
      expect(g.adjStart[to + 1] - g.adjStart[to], 0);
    });

    test('une autoroute n\'existe pas à vélo', () {
      final g = _graph([
        ([0, 0, 100, 0], const RoadAttributes(roadClass: 'motorway')),
        ([0, 10, 100, 10], _minor),
      ], mobility: MatchMobility.bike);
      expect(g.edgeCount, 1);
    });

    test('projection et tranches d\'arête', () {
      final g = _graph([
        ([0, 0, 100, 0, 100, 100], _minor),
      ]);
      final p = g.project(150, 50, 60);
      expect(p, hasLength(1));
      expect(p.single.offset, closeTo(150, 1e-9));
      expect(p.single.distance, closeTo(50, 1e-9));
      expect(g.slice(0, 50, 150), [50.0, 0.0, 100.0, 0.0, 100.0, 50.0]);
      expect(g.slice(0, 150, 50), [100.0, 50.0, 100.0, 0.0, 50.0, 0.0]);
    });
  });

  test('simplifyPolyline garde les coins, efface le tremblement', () {
    final shaky = <double>[];
    for (var x = 0; x <= 100; x += 5) {
      shaky.addAll([x.toDouble(), x.isEven ? 1 : -1]);
    }
    for (var y = 5; y <= 100; y += 5) {
      shaky.addAll([y.isEven ? 101 : 99, y.toDouble()]);
    }
    final simple = simplifyPolyline(shaky, 5);
    expect(simple.length, lessThanOrEqualTo(8));
    // Le coin (≈ 100, 0) est gardé.
    var corner = false;
    for (var i = 0; i + 1 < simple.length; i += 2) {
      if ((simple[i] - 100).abs() < 3 && simple[i + 1].abs() < 3) corner = true;
    }
    expect(corner, isTrue);
  });

  test('cleanPath retire les allers-retours', () {
    expect(cleanPath([0, 0, 10, 0, 20, 0, 10, 0, 10, 10]), [
      0.0,
      0.0,
      10.0,
      0.0,
      10.0,
      10.0,
    ]);
  });
}
