import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

// La France, telle que le serveur la renvoie.
const _france = MapLatLngBounds(
  north: 51.1,
  south: 41.3,
  east: 9.6,
  west: -5.2,
);

// Un cadre à cheval sur l'antiméridien : son est est à l'ouest de son ouest.
const _fidji = MapLatLngBounds(
  north: -16.0,
  south: -19.0,
  east: -178.0,
  west: 177.0,
);

void main() {
  group('PlateProjection', () {
    test('les coins du cadre tombent sur les coins de la planche', () {
      final projection = PlateProjection.fit(_france);

      final nw = projection.project(const LatLng(51.1, -5.2));
      final se = projection.project(const LatLng(41.3, 9.6));

      expect(nw.fx, closeTo(0, 1e-9));
      expect(nw.fy, closeTo(0, 1e-9));
      expect(se.fx, closeTo(1, 1e-9));
      expect(se.fy, closeTo(1, 1e-9));
    });

    test('le nord est en haut', () {
      final projection = PlateProjection.fit(_france);

      final nord = projection.project(const LatLng(50.0, 2.0));
      final sud = projection.project(const LatLng(43.0, 2.0));

      expect(nord.fy, lessThan(sud.fy));
    });

    test("l'allongement est celui de Mercator, pas celui des degrés", () {
      // 14,8° de longitude pour 9,8° de latitude : en degrés le cadre serait
      // 1,51 fois plus large que haut. Mercator étire la latitude d'environ
      // 1,45 à cette hauteur, et le rapport tombe à 1,04 — la France est
      // presque carrée sur une planche, ce qu'une projection en degrés
      // n'aurait pas montré.
      final projection = PlateProjection.fit(_france);

      expect(projection.aspect, closeTo(1.04, 0.01));
    });

    test('un cadre à cheval sur l’antiméridien se déroule', () {
      final projection = PlateProjection.fit(_fidji);

      final ouest = projection.project(const LatLng(-17.5, 177.0));
      final milieu = projection.project(const LatLng(-17.5, 179.5));
      final est = projection.project(const LatLng(-17.5, -178.0));

      expect(ouest.fx, closeTo(0, 1e-9));
      expect(est.fx, closeTo(1, 1e-9));
      expect(milieu.fx, inExclusiveRange(0, 1));
    });

    test('un point hors du cadre sort de la planche', () {
      final projection = PlateProjection.fit(_france);

      // Madrid, au sud-ouest de la France.
      final madrid = projection.project(const LatLng(40.4, -3.7));

      expect(madrid.fy, greaterThan(1));
      expect(madrid.fx, inExclusiveRange(0, 1));
    });

    test('une emprise dégénérée ne divise pas par zéro', () {
      const point = MapLatLngBounds(
        north: 48.11,
        south: 48.11,
        east: -1.68,
        west: -1.68,
      );

      final projection = PlateProjection.fit(point);

      final here = projection.project(const LatLng(48.11, -1.68));

      expect(here.fx.isFinite, isTrue);
      expect(projection.aspect.isFinite, isTrue);
    });
  });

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

    test('la Russie est en Europe, comme chez Natural Earth', () {
      expect(homeContinent(monde, 'RU')?.name, 'Europe');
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
