import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';

MapLatLngBounds boxOf(double west, double south, double east, double north) =>
    MapLatLngBounds(west: west, south: south, east: east, north: north);

List<LatLng> ringOf(double west, double south, double east, double north) => [
  LatLng(south, west),
  LatLng(south, east),
  LatLng(north, east),
  LatLng(north, west),
  LatLng(south, west),
];

StoredTerritory stored(
  String name, {
  required TerritoryLevel level,
  TerritoryId? parent,
  double west = 0,
  double south = 0,
  double east = 10,
  double north = 10,
  List<List<LatLng>> holes = const [],
  int color = 0,
}) => StoredTerritory(
  id: TerritoryId(name),
  parentId: parent,
  name: name,
  level: level,
  bounds: boxOf(west, south, east, north),
  colorIndex: color,
  parts: [(outline: ringOf(west, south, east, north), holes: holes)],
);

/// Monde → Europe → France → Bretagne, et l'Asie à côté.
TerritoryAtlas treeOf() {
  final monde = stored(
    'Monde',
    level: TerritoryLevel.world,
    west: -180,
    south: -85,
    east: 180,
    north: 85,
  );
  final europe = stored(
    'Europe',
    level: TerritoryLevel.continent,
    parent: monde.id,
    west: -10,
    south: 35,
    east: 30,
    north: 70,
  );
  final asie = stored(
    'Asie',
    level: TerritoryLevel.continent,
    parent: monde.id,
    west: 30,
    south: 0,
    east: 150,
    north: 70,
  );
  final france = stored(
    'France',
    level: TerritoryLevel.country,
    parent: europe.id,
    west: -5,
    south: 41,
    east: 9,
    north: 51,
  );
  final espagne = stored(
    'Espagne',
    level: TerritoryLevel.country,
    parent: europe.id,
    west: -9,
    south: 36,
    east: 3,
    north: 43,
  );
  final bretagne = stored(
    'Bretagne',
    level: TerritoryLevel.region,
    parent: france.id,
    west: -5,
    south: 47,
    east: -1,
    north: 49,
  );
  return TerritoryAtlas.of('v1', [
    monde,
    europe,
    asie,
    france,
    espagne,
    bretagne,
  ]);
}

void main() {
  group('TerritoryAtlas', () {
    test('la racine est l’échelle la plus large, pas la première par nom', () {
      // Un import laisse des orphelins : les régions dont le pays manque à la
      // source des pays. « 'Eua » (Tonga) passait devant « Monde ».
      final atlas = TerritoryAtlas.of('v1', [
        stored('Monde', level: TerritoryLevel.world),
        stored("'Eua", level: TerritoryLevel.region),
      ]);

      expect(atlas.root!.name, 'Monde');
    });

    test('la racine est le territoire sans parent', () {
      expect(treeOf().root?.name, 'Monde');
    });

    test('une planche se compose sans requête', () {
      final plate = treeOf().plate(const TerritoryId('France'));

      expect(plate?.frame.name, 'France');
      expect([for (final c in plate!.children) c.name], ['Bretagne']);
      expect([for (final a in plate.ancestors) a.name], ['Monde', 'Europe']);
    });

    test('un cadre nul demande la racine, comme l’ancienne requête', () {
      final plate = treeOf().plate(null);

      expect(plate?.frame.name, 'Monde');
      expect([for (final c in plate!.children) c.name], ['Asie', 'Europe']);
    });

    test('un cadre inconnu ne rend rien', () {
      expect(treeOf().plate(const TerritoryId('Atlantide')), isNull);
    });

    test('les ancêtres vont du plus large au parent', () {
      final chain = treeOf().ancestorsOf(const TerritoryId('Bretagne'));

      expect([for (final t in chain) t.name], ['Monde', 'Europe', 'France']);
    });

    group('at', () {
      test('trouve le territoire du niveau demandé sous le point', () {
        final found = treeOf().at(LatLng(46, 2), TerritoryLevel.country);

        expect(found?.name, 'France');
      });

      test('ne confond pas les niveaux', () {
        final found = treeOf().at(LatLng(46, 2), TerritoryLevel.continent);

        expect(found?.name, 'Europe');
      });

      test('ne rend rien en pleine mer', () {
        expect(
          treeOf().at(LatLng(-40, -30), TerritoryLevel.country),
          isNull,
        );
      });

      test('le plus serré gagne quand deux contours se recouvrent', () {
        // Deux pays qui se chevauchent, comme deux contours simplifiés chacun
        // pour soi peuvent le faire sur leur frontière commune.
        final large = stored('Large', level: TerritoryLevel.country);
        final petit = stored(
          'Petit',
          level: TerritoryLevel.country,
          west: 4,
          south: 4,
          east: 6,
          north: 6,
        );
        final atlas = TerritoryAtlas.of('v1', [large, petit]);

        expect(atlas.at(LatLng(5, 5), TerritoryLevel.country)?.name, 'Petit');
      });

      test('une enclave ne répond pas pour le territoire qui l’entoure', () {
        // C'est le cas Lesotho / Afrique du Sud, et la raison pour laquelle
        // les trous voyagent jusqu'ici.
        final autour = stored(
          'Autour',
          level: TerritoryLevel.country,
          holes: [ringOf(4, 4, 6, 6)],
        );
        final atlas = TerritoryAtlas.of('v1', [autour]);

        expect(atlas.at(LatLng(1, 1), TerritoryLevel.country)?.name, 'Autour');
        expect(atlas.at(LatLng(5, 5), TerritoryLevel.country), isNull);
      });
    });

    group('search', () {
      test('trouve par préfixe, sans tenir compte de la casse', () {
        final hits = treeOf().search('fra');

        expect([for (final t in hits) t.name], ['France']);
      });

      test('le nom exact passe devant', () {
        final atlas = TerritoryAtlas.of('v1', [
          stored('Loire', level: TerritoryLevel.subregion),
          stored('Loire-Atlantique', level: TerritoryLevel.region),
        ]);

        final hits = atlas.search('loire');

        expect([for (final t in hits) t.name], [
          'Loire',
          'Loire-Atlantique',
        ]);
      });

      test('à défaut, du plus large au plus fin', () {
        final atlas = TerritoryAtlas.of('v1', [
          stored('Vamosie du Nord', level: TerritoryLevel.region),
          stored('Vamosie', level: TerritoryLevel.country),
        ]);

        final hits = atlas.search('vamosi');

        expect([for (final t in hits) t.name], [
          'Vamosie',
          'Vamosie du Nord',
        ]);
      });

      test('un préfixe vide ne cherche rien', () {
        expect(treeOf().search('  '), isEmpty);
      });

      test('la limite est tenue', () {
        expect(treeOf().search('', limit: 1), isEmpty);
        expect(treeOf().search('e', limit: 1).length, lessThanOrEqualTo(1));
      });
    });

    test('un territoire sans morceau n’a pas de contour à dessiner', () {
      expect(bare().asTerritory().outline, isNull);
    });

    test('sans morceau, c’est la boîte qui répond au doigt', () {
      // L'ossature arrive avant les contours : un appui doit répondre tout de
      // suite, plus largement, au lieu de ne rien faire.
      expect(bare().holds(LatLng(0, 0)), isTrue);
      expect(bare().holds(LatLng(5, 5)), isFalse);
    });

    group('withShapes', () {
      test('les contours rejoignent l’ossature', () {
        final ossature = TerritoryAtlas.of('v1', [bare()]);

        final complet = ossature.withShapes((
          version: 'v1',
          parts: {
            const TerritoryId('Nu'): [
              (outline: ringOf(-1, -1, 0, 0), holes: const <List<LatLng>>[]),
            ],
          },
        ));

        expect(complet.find(const TerritoryId('Nu'))!.parts, hasLength(1));
        // Le contour sert désormais le test au doigt, plus large que la boîte.
        expect(
          complet.find(const TerritoryId('Nu'))!.holds(LatLng(0.5, 0.5)),
          isFalse,
        );
      });

      test('une version qui diverge laisse l’arbre intact', () {
        // Un réimport tombé entre les deux requêtes : les identifiants ont
        // changé, et les contours iraient se coller sur les mauvais.
        final ossature = TerritoryAtlas.of('v1', [bare()]);

        final apres = ossature.withShapes((
          version: 'v2',
          parts: {
            const TerritoryId('Nu'): [
              (outline: ringOf(-1, -1, 0, 0), holes: const <List<LatLng>>[]),
            ],
          },
        ));

        expect(apres.find(const TerritoryId('Nu'))!.parts, isEmpty);
      });

      test('un territoire absent des contours garde son ossature', () {
        final ossature = TerritoryAtlas.of('v1', [bare()]);

        final apres = ossature.withShapes((version: 'v1', parts: const {}));

        expect(apres.find(const TerritoryId('Nu')), isNotNull);
        expect(apres.find(const TerritoryId('Nu'))!.parts, isEmpty);
      });
    });
  });
}

/// Un territoire d'ossature : connu, mais sans contour encore.
StoredTerritory bare() => const StoredTerritory(
  id: TerritoryId('Nu'),
  parentId: null,
  name: 'Nu',
  level: TerritoryLevel.world,
  bounds: MapLatLngBounds(west: -1, south: -1, east: 1, north: 1),
  colorIndex: 0,
  parts: [],
);
