import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:discovery_application/discovery_application.dart';

// La France, telle que le serveur la renvoie.
const _france = MapLatLngBounds(
  north: 51.1,
  south: 41.3,
  east: 9.6,
  west: -5.2,
);

void main() {
  group('visibleRows', () {
    ({int first, int last}) rows({
      required double offset,
      int count = 20,
      double viewport = 400,
      double row = 196,
    }) => visibleRows(
      scrollOffset: offset,
      viewportHeight: viewport,
      rowHeight: row,
      count: count,
    );

    test('en haut, les lignes qui tiennent dans la vue', () {
      // 400 px de vue, 196 px par ligne : deux lignes entières et un bout.
      expect(rows(offset: 0), (first: 0, last: 2));
    });

    test('la ligne coupée en haut compte encore', () {
      expect(rows(offset: 100), (first: 0, last: 2));
      expect(rows(offset: 196), (first: 1, last: 3));
    });

    test('la fenêtre ne dépasse pas la dernière ligne', () {
      expect(rows(offset: 196 * 19, count: 20), (first: 19, last: 19));
    });

    test('une liste vide donne une fenêtre vide', () {
      final window = rows(offset: 0, count: 0);

      expect(window.last, lessThan(window.first));
    });

    test('un défilement négatif est traité comme le haut', () {
      expect(rows(offset: -80), (first: 0, last: 2));
    });

    test('une vue sans hauteur ne montre rien', () {
      final window = rows(offset: 0, viewport: 0);

      expect(window.last, lessThan(window.first));
    });

    group('en grille', () {
      ({int first, int last}) cards({required double offset, int count = 20}) =>
          visibleRows(
            scrollOffset: offset,
            viewportHeight: 400,
            rowHeight: 196,
            count: count,
            columns: 3,
          );

      test('les lignes visibles comptent avec toutes leurs cartes', () {
        // Trois lignes à l'écran, trois cartes par ligne.
        expect(cards(offset: 0), (first: 0, last: 8));
        expect(cards(offset: 196), (first: 3, last: 11));
      });

      test("la dernière ligne, incomplète, s'arrête à la dernière carte", () {
        expect(cards(offset: 196 * 6, count: 20), (first: 18, last: 19));
      });
    });
  });

  group('AtlasPlate', () {
    Territory territory(String id, TerritoryLevel level) => Territory(
      id: TerritoryId(id),
      name: id,
      level: level,
      parentId: null,
      bounds: _france,
      outline: null,
    );

    test('le parent est le dernier ancêtre', () {
      final plate = AtlasPlate(
        frame: territory('rennes', TerritoryLevel.locality),
        ancestors: [
          territory('monde', TerritoryLevel.world),
          territory('france', TerritoryLevel.country),
          territory('bretagne', TerritoryLevel.region),
        ],
        children: const [],
      );

      expect(plate.parent?.name, 'bretagne');
    });

    test('au monde, il n’y a rien au-dessus', () {
      final plate = AtlasPlate(
        frame: territory('monde', TerritoryLevel.world),
        ancestors: const [],
        children: [territory('france', TerritoryLevel.country)],
      );

      expect(plate.parent, isNull);
    });
  });

  group('homeContinent', () {
    Territory continent(String name) => Territory(
      id: TerritoryId(name),
      name: name,
      level: TerritoryLevel.continent,
      parentId: null,
      bounds: _france,
      outline: null,
    );

    // La planche du monde, telle que le serveur la renvoie : sans contour,
    // ses continents pour enfants.
    final monde = AtlasPlate(
      frame: Territory(
        id: const TerritoryId('monde'),
        name: 'Monde',
        level: TerritoryLevel.world,
        parentId: null,
        bounds: _france,
        outline: null,
      ),
      ancestors: const [],
      children: [
        continent('Europe'),
        continent('Asie'),
        continent('Amérique du Nord'),
      ],
    );

    test('un pays d’Europe vise l’Europe', () {
      expect(homeContinent(monde, 'FR')?.name, 'Europe');
    });

    test('le code est lu sans tenir compte de la casse', () {
      expect(homeContinent(monde, 'jp')?.name, 'Asie');
    });

    test('un nom accentué se rapproche quand même', () {
      expect(homeContinent(monde, 'US')?.name, 'Amérique du Nord');
    });

    test('la Russie est en Asie, à l’encontre de Natural Earth', () {
      expect(homeContinent(monde, 'RU')?.name, 'Asie');
    });

    test('la Turquie est en Asie, comme chez Natural Earth', () {
      expect(homeContinent(monde, 'TR')?.name, 'Asie');
    });

    test('un appareil sans pays reste au monde', () {
      expect(homeContinent(monde, null), isNull);
    });

    test('un code inconnu reste au monde', () {
      expect(homeContinent(monde, 'ZZ'), isNull);
    });

    test('un continent absent de la planche reste au monde', () {
      expect(homeContinent(monde, 'BR'), isNull);
    });

    test('un import sans continents reste au monde', () {
      final sansContinents = AtlasPlate(
        frame: monde.frame,
        ancestors: const [],
        children: [
          Territory(
            id: const TerritoryId('france'),
            name: 'Europe', // même nom, mais ce n’est pas un continent
            level: TerritoryLevel.country,
            parentId: null,
            bounds: _france,
            outline: null,
          ),
        ],
      );

      expect(homeContinent(sansContinents, 'FR'), isNull);
    });
  });
}
