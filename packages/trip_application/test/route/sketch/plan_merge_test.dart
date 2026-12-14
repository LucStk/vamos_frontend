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
}
