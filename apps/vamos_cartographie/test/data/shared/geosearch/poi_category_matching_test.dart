import 'package:flutter_test/flutter_test.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';

void main() {
  test('le début d\'un mot-clé suffit, dès deux lettres', () {
    expect(PoiCategory.matching('font'), [PoiCategory.eau]);
    expect(PoiCategory.matching('camp'), [PoiCategory.camping]);
    expect(PoiCategory.matching('potable'), [PoiCategory.eau]);
    expect(PoiCategory.matching('f'), isEmpty);
    expect(PoiCategory.matching('  '), isEmpty);
  });

  test('accents, majuscules, apostrophes et pluriels ne comptent pas', () {
    expect(PoiCategory.matching('Gîtes'), [PoiCategory.hebergement]);
    expect(PoiCategory.matching('Fontaines '), [PoiCategory.eau]);
    expect(PoiCategory.matching("point d'eau"), [PoiCategory.eau]);
    expect(PoiCategory.matching('Points de vue'), [PoiCategory.pointDeVue]);
  });

  test('un nom de lieu ne propose rien', () {
    expect(PoiCategory.matching('Lyon'), isEmpty);
    expect(PoiCategory.matching('Fontainebleau'), isEmpty);
  });

  test('chaque mot-clé trouve sa catégorie', () {
    for (final category in PoiCategory.values) {
      for (final keyword in category.keywords) {
        expect(PoiCategory.matching(keyword), contains(category));
      }
    }
  });
}
