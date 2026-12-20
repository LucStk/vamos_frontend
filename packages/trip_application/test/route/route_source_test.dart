import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

/// Un calque qui passe par [points] (lat, lng), d'une seule mobilité.
StoredSketch layer(
  String id,
  List<(double, double)> points, {
  MobilityType mobility = MobilityType.bike,
}) => StoredSketch.singleEdge(
  id: Id<StoredSketch>(id),
  startPoint: LatLng(points.first.$1, points.first.$2),
  points: [for (final (lat, lng) in points.skip(1)) LatLng(lat, lng)],
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: [StoredSpan(0, mobility)],
  updatedAt: DateTime(2026, 12, 14),
);

// ouest : 6.00 → 6.10, est : 6.10 → 6.20, à la latitude 45.
final west = layer('west', [(45, 6.0), (45, 6.05), (45, 6.1)]);
final east = layer('east', [
  (45, 6.1),
  (45, 6.15),
  (45, 6.2),
], mobility: MobilityType.train);

// La route parcourt l'ouest, puis l'est jusqu'à 6.15.
const source = RouteSource(
  pieces: [RoutePiece('west'), RoutePiece('east')],
  cursor: RouteCursor(1, LatLng(45, 6.15), 0.5),
);

List<(double, double)> coords(List<LatLng> line) => [
  for (final p in line)
    (
      double.parse(p.latitude.toStringAsFixed(4)),
      double.parse(p.longitude.toStringAsFixed(4)),
    ),
];

void main() {
  test('lit les calques et le curseur du serveur', () {
    final read = RouteSource.fromJson({
      'pieces': [
        {'layer': 'west', 'reversed': false},
        {'layer': 'east', 'reversed': false},
      ],
      'cursor': {
        'piece': 1,
        'point': {'lat': 45.0, 'lng': 6.15},
        'along': 0.5,
      },
    });
    expect(read, source);
    expect(read!.uses('east'), isTrue);
    expect(read.uses('nord'), isFalse);
  });

  test('sans source, ou illisible : null', () {
    expect(RouteSource.fromJson(null), isNull);
    expect(RouteSource.fromJson({'pieces': 'x'}), isNull);
  });

  test('la route : les calques bout à bout, coupés au curseur', () {
    final route = source.derive([west, east])!;
    expect(coords(route.geometry), [
      (45, 6.0),
      (45, 6.05),
      (45, 6.1),
      (45, 6.15),
    ]);
    expect(route.mobilities, [
      (startIndex: 0, mobility: MobilityType.bike),
      (startIndex: 2, mobility: MobilityType.train),
    ]);
  });

  test('un calque retouché change la route', () {
    final north = layer('west', [(45, 6.0), (45.02, 6.05), (45, 6.1)]);
    final resolved = source.resolved([north, east])!;
    expect(coords(resolved.derive([north, east])!.geometry), [
      (45, 6.0),
      (45.02, 6.05),
      (45, 6.1),
      (45, 6.15),
    ]);
  });

  test('la gomme emporte le curseur : il recule au nouveau bout', () {
    final rubbed = layer('east', [
      (45, 6.1),
      (45, 6.12),
    ], mobility: MobilityType.train);
    final resolved = source.resolved([west, rubbed])!;
    expect(resolved.cursor.point, const LatLng(45, 6.12));
    expect(coords(resolved.derive([west, rubbed])!.geometry).last, (45, 6.12));
  });

  test('le calque du curseur supprimé : bout du précédent', () {
    final resolved = source.resolved([west])!;
    expect(resolved.pieces, [const RoutePiece('west')]);
    expect(coords(resolved.derive([west])!.geometry), [
      (45, 6.0),
      (45, 6.05),
      (45, 6.1),
    ]);
  });

  test('plus aucun calque : plus de route', () {
    expect(source.resolved([]), isNull);
  });

  test('un morceau parcouru à rebours garde ses portions', () {
    const back = RouteSource(
      pieces: [RoutePiece('east', reversed: true)],
      cursor: RouteCursor(0, LatLng(45, 6.1), 1),
    );
    final route = back.derive([east])!;
    expect(coords(route.geometry), [(45, 6.2), (45, 6.15), (45, 6.1)]);
    expect(route.mobilities, [(startIndex: 0, mobility: MobilityType.train)]);
  });

  group('poser le curseur', () {
    // Un troisième calque, au bout de l'est, et un calque isolé au nord.
    final further = layer('further', [(45, 6.2), (45, 6.25), (45, 6.3)]);
    final north = layer('north', [(46, 6.0), (46, 6.1)]);
    final sketches = [west, east, further, north];
    const origin = LatLng(45, 6.0);

    test('plus loin sur son calque : la route avance', () {
      final move = moveRouteCursor(
        source,
        const LatLng(45, 6.18),
        sketches,
        origin: origin,
      )!;
      expect(move.forward, isTrue);
      expect(move.source.layers, ['west', 'east']);
      expect(coords(move.source.derive(sketches)!.geometry).last, (45.0, 6.18));
    });

    test('sur un calque qui suit : la route le rejoint', () {
      final move = moveRouteCursor(
        source,
        const LatLng(45, 6.27),
        sketches,
        origin: origin,
      )!;
      expect(move.forward, isTrue);
      expect(move.source.layers, ['west', 'east', 'further']);
      expect(coords(move.source.derive(sketches)!.geometry).last, (45.0, 6.27));
    });

    test('sur ce qu\'elle a parcouru : la route recule', () {
      final move = moveRouteCursor(
        source,
        const LatLng(45, 6.07),
        sketches,
        origin: origin,
      )!;
      expect(move.forward, isFalse);
      expect(move.source.layers, ['west']);
      expect(coords(move.source.derive(sketches)!.geometry), [
        (45.0, 6.0),
        (45.0, 6.05),
        (45.0, 6.07),
      ]);
    });

    test(
      'sur un calque aux sommets serrés : le curseur se pose sur la cible',
      () {
        // Un sommet tous les ~16 m : à 50 m près, bien des arêtes sont à
        // égalité.
        final dense = layer('dense', [
          for (var i = 0; i <= 500; i++) (45.0, 6.0 + i * 0.0002),
        ]);
        const end = RouteSource(
          pieces: [RoutePiece('dense')],
          cursor: RouteCursor(0, LatLng(45, 6.1), 1),
        );
        final back = moveRouteCursor(end, const LatLng(45, 6.0931), [
          dense,
        ], origin: origin)!;
        expect(back.forward, isFalse);
        expect(coords(back.source.derive([dense])!.geometry).last, (
          45.0,
          6.0931,
        ));
      },
    );

    test('sur un calque où rien ne mène : rien', () {
      expect(
        moveRouteCursor(
          source,
          const LatLng(46, 6.05),
          sketches,
          origin: origin,
        ),
        isNull,
      );
    });

    test('sans route encore : elle part du départ', () {
      final move = moveRouteCursor(
        null,
        const LatLng(45, 6.12),
        sketches,
        origin: origin,
      )!;
      expect(move.source.layers, ['west', 'east']);
      expect(coords(move.source.derive(sketches)!.geometry).first, (45.0, 6.0));
    });

    group('à un raccord au milieu d\'un calque', () {
      // La branche part du milieu de l'ouest, vers le nord ; le sud arrive
      // au milieu de l'est.
      final branch = layer('branch', [(45, 6.05), (45.05, 6.05)]);
      final south = layer('south', [(44.95, 6.15), (45, 6.15)]);
      final junctions = [west, east, branch, south];

      test('la route suit l\'ouest jusqu\'au raccord, puis la branche', () {
        final move = moveRouteCursor(
          null,
          const LatLng(45.03, 6.05),
          junctions,
          origin: origin,
        )!;
        expect(move.source.layers, ['west', 'branch']);
        expect(move.source.pieces.first.exit, const LatLng(45, 6.05));
        expect(coords(move.source.derive(junctions)!.geometry), [
          (45.0, 6.0),
          (45.0, 6.05),
          (45.03, 6.05),
        ]);
      });

      test('reculer avant le raccord rend l\'ouest entier', () {
        final on = moveRouteCursor(
          null,
          const LatLng(45.03, 6.05),
          junctions,
          origin: origin,
        )!.source;
        final back = moveRouteCursor(
          on,
          const LatLng(45, 6.03),
          junctions,
          origin: origin,
        )!;
        expect(back.forward, isFalse);
        expect(back.source.pieces, [const RoutePiece('west')]);
        final ahead = moveRouteCursor(
          back.source,
          const LatLng(45, 6.15),
          junctions,
          origin: origin,
        )!;
        expect(ahead.source.layers, ['west', 'east']);
      });

      test('on entre dans un calque au milieu, là où le précédent finit', () {
        const fromSouth = RouteSource(
          pieces: [RoutePiece('south')],
          cursor: RouteCursor(0, LatLng(44.97, 6.15), 0.4),
        );
        final move = moveRouteCursor(
          fromSouth,
          const LatLng(45, 6.18),
          junctions,
          origin: origin,
        )!;
        expect(move.source.pieces.last.entry, const LatLng(45, 6.15));
        expect(coords(move.source.derive(junctions)!.geometry), [
          (44.95, 6.15),
          (45.0, 6.15),
          (45.0, 6.18),
        ]);
      });
    });
  });
}
