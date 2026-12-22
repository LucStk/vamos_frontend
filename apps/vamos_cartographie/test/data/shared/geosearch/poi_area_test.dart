import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/poi_area.dart';

void main() {
  const view = MapLatLngBounds(
    north: 48.2,
    south: 48.0,
    east: -1.5,
    west: -1.8,
  );

  test('la zone demandée est la vue agrandie deux fois', () {
    final area = PoiArea.around(view)!;
    expect(area.north, closeTo(48.3, 1e-9));
    expect(area.south, closeTo(47.9, 1e-9));
    expect(area.east, closeTo(-1.35, 1e-9));
    expect(area.west, closeTo(-1.95, 1e-9));
    expect(PoiArea.covers(area, view), isTrue);
  });

  test('l\'agrandissement reste sous le côté maximal du serveur', () {
    const wide = MapLatLngBounds(
      north: 50.0,
      south: 48.0,
      east: 0.7,
      west: -1.8,
    );
    final area = PoiArea.around(wide)!;
    expect(area.east - area.west, lessThanOrEqualTo(PoiArea.maxSpanDeg + 1e-9));
    expect(PoiArea.covers(area, wide), isTrue);
  });

  test('une vue trop large n\'est pas demandée', () {
    const huge = MapLatLngBounds(north: 51, south: 47, east: 2, west: -2);
    expect(PoiArea.around(huge), isNull);
  });

  test('des points manquants sont redemandés quand on zoome', () {
    final area = PoiArea.around(view)!;
    const closer = MapLatLngBounds(
      north: 48.12,
      south: 48.08,
      east: -1.6,
      west: -1.7,
    );
    expect(PoiArea.isDetailedEnough(area, view), isTrue);
    expect(PoiArea.isDetailedEnough(area, closer), isFalse);
  });

  test('une vue qui sort de la zone chargée n\'est pas couverte', () {
    final area = PoiArea.around(view)!;
    const moved = MapLatLngBounds(
      north: 48.5,
      south: 48.3,
      east: -1.5,
      west: -1.8,
    );
    expect(PoiArea.covers(area, moved), isFalse);
  });
}
