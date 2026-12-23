import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/mappers/geosearch_mappers.dart';

void main() {
  test("l'exemple de la documentation du format", () {
    expect(decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@'), const [
      LatLng(38.5, -120.2),
      LatLng(40.7, -120.95),
      LatLng(43.252, -126.453),
    ]);
  });

  test('une ligne vide', () => expect(decodePolyline(''), isEmpty));
}
