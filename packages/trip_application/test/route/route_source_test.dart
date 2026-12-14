import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

void main() {
  test('lit les calques et le curseur du serveur', () {
    final source = RouteSource.fromJson({
      'pieces': [
        {'layer': 'ouest', 'reversed': false},
        {'layer': 'est', 'reversed': true},
      ],
      'cursor': {
        'piece': 1,
        'point': {'lat': 45.0, 'lng': 6.15},
        'along': 0.5,
      },
    });
    expect(source?.layers, ['ouest', 'est']);
    expect(source?.cursor, const LatLng(45.0, 6.15));
    expect(source!.uses('est'), isTrue);
    expect(source.uses('nord'), isFalse);
  });

  test('sans source, ou illisible : null', () {
    expect(RouteSource.fromJson(null), isNull);
    expect(RouteSource.fromJson({'pieces': 'x'}), isNull);
  });
}
