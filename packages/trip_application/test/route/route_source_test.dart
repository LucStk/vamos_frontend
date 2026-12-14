import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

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
}
