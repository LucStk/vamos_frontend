import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

StoredSketch _layer(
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

void main() {
  final west = _layer('west', [(45, 6.0), (45, 6.05), (45, 6.1)]);

  test('la source se met au bout de la cible, qui garde son sens', () {
    final east = _layer('east', [(45, 6.2), (45, 6.15), (45, 6.1)]);
    final merged = mergedInto(west, east)!;
    expect(merged.id, west.id);
    expect(merged.line, const [
      LatLng(45, 6.0),
      LatLng(45, 6.05),
      LatLng(45, 6.1),
      LatLng(45, 6.15),
      LatLng(45, 6.2),
    ]);
    expect(merged.edge.mobilities, const [StoredSpan(0, MobilityType.bike)]);
  });

  test('une source qui arrive au début de la cible passe devant', () {
    final before = _layer('before', [(45, 5.9), (45, 6.0)]);
    expect(mergedInto(west, before)!.line.first, const LatLng(45, 5.9));
  });

  test('deux mobilités ne fusionnent pas en un calque', () {
    final train = _layer('train', [
      (45, 6.1),
      (45, 6.2),
    ], mobility: MobilityType.train);
    expect(mergedInto(west, train), isNull);
  });

  test('deux calques qui ne se touchent pas bout à bout ne fusionnent pas', () {
    final branch = _layer('branch', [(45, 6.05), (45.05, 6.05)]);
    expect(mergedInto(west, branch), isNull);
  });

  group('un calque posé par ses deux bouts sur un autre', () {
    final road = _layer('road', [
      (45, 6.0),
      (45, 6.02),
      (45, 6.04),
      (45, 6.06),
      (45, 6.08),
    ]);
    // Un détour au nord, de 6.03 à 6.07 sur la route.
    final detour = _layer('detour', [(45, 6.03), (45.01, 6.05), (45, 6.07)]);
    const spliced = [
      LatLng(45, 6.0),
      LatLng(45, 6.02),
      LatLng(45, 6.03),
      LatLng(45.01, 6.05),
      LatLng(45, 6.07),
      LatLng(45, 6.08),
    ];

    test('remplace la partie entre ses bouts', () {
      final merged = mergedInto(road, detour)!;
      expect(merged.id, road.id);
      expect(merged.line, spliced);
    });

    test('dans le sens du calque qui le porte, même pris à rebours', () {
      final back = _layer('back', [(45, 6.07), (45.01, 6.05), (45, 6.03)]);
      expect(mergedInto(road, back)!.line, spliced);
    });

    test('quel que soit celui où l\'on fond l\'autre', () {
      final merged = mergedInto(detour, road)!;
      expect(merged.id, detour.id);
      expect(merged.line, spliced);
    });

    test('garde les portions de chacun', () {
      final drawnRoad = StoredSketch.singleEdge(
        id: const Id<StoredSketch>('r'),
        startPoint: const LatLng(45, 6.0),
        points: const [
          LatLng(45, 6.02),
          LatLng(45, 6.04),
          LatLng(45, 6.06),
          LatLng(45, 6.08),
        ],
        sources: const [
          StoredSpan(0, GeometrySource.drawn),
          StoredSpan(3, GeometrySource.computed),
        ],
        mobilities: const [StoredSpan(0, MobilityType.bike)],
        updatedAt: DateTime(2026, 12, 14),
      );
      final routed = StoredSketch.singleEdge(
        id: const Id<StoredSketch>('d'),
        startPoint: const LatLng(45, 6.03),
        points: const [LatLng(45.01, 6.05), LatLng(45, 6.07)],
        sources: const [StoredSpan(0, GeometrySource.computed)],
        mobilities: const [StoredSpan(0, MobilityType.bike)],
        updatedAt: DateTime(2026, 12, 14),
      );
      expect(mergedInto(drawnRoad, routed)!.edge.sources, const [
        StoredSpan(0, GeometrySource.drawn),
        StoredSpan(2, GeometrySource.computed),
      ]);
    });
  });
}
