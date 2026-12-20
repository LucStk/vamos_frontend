import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

StoredSketch _sketch(String id, List<LatLng> line) => StoredSketch.singleEdge(
  id: Id<StoredSketch>(id),
  startPoint: line.first,
  points: line.sublist(1),
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: const [StoredSpan(0, MobilityType.bike)],
  updatedAt: DateTime(2026, 12, 20),
);

void main() {
  final route = RouteRemoteModel(
    id: TripId('t'),
    startPoint: const LatLng(45, 6),
    geometry: const [LatLng(45, 6), LatLng(45.1, 6.1)],
  );

  test('sans rien, pas d’emprise', () {
    expect(tripExtent(null, const []), isNull);
  });

  test('la route seule : son départ et sa géométrie', () {
    final b = tripExtent(route, const [])!;
    expect((b.south, b.west, b.north, b.east), (45, 6, 45.1, 6.1));
  });

  test('les tracés élargissent l’emprise, points intérieurs compris', () {
    final b = tripExtent(route, [
      // Le point intérieur va plus au nord que les deux bouts.
      _sketch('a', const [
        LatLng(45.1, 6.1),
        LatLng(45.5, 6.2),
        LatLng(45, 6.3),
      ]),
      _sketch('b', const [LatLng(44.8, 5.9), LatLng(44.9, 5.95)]),
    ])!;
    expect((b.south, b.west, b.north, b.east), (44.8, 5.9, 45.5, 6.3));
  });

  test(
    'un voyage sans route garde l’emprise de son départ et de ses tracés',
    () {
      final origin = RouteRemoteModel(
        id: TripId('t'),
        startPoint: const LatLng(45, 6),
        geometry: const [],
      );
      final b = tripExtent(origin, [
        _sketch('a', const [LatLng(45, 6), LatLng(45.2, 6.4)]),
      ])!;
      expect((b.south, b.west, b.north, b.east), (45, 6, 45.2, 6.4));
    },
  );
}
