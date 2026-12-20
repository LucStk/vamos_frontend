import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:discovery_application/discovery_application.dart';

/// Un fichier tel que `export_territories` l'écrit, relu par `jsonDecode`.
Map<String, dynamic> fileOf(List<Map<String, Object?>> territories) =>
    jsonDecode(jsonEncode({'version': 'v1', 'territories': territories}))
        as Map<String, dynamic>;

Map<String, Object?> entry(
  String id, {
  String? parent,
  int level = 2,
  List<Object> shape = const [],
}) => {
  'id': id,
  'parentId': parent,
  'name': id,
  'level': level,
  'colorIndex': 1,
  'bounds': {'minLng': 0, 'minLat': 0, 'maxLng': 10, 'maxLat': 10},
  'shape': shape,
};

void main() {
  group('decodeTerritoryFile', () {
    test('la hiérarchie et la version arrivent telles quelles', () {
      final atlas = decodeTerritoryFile(
        fileOf([
          entry('Monde', level: 0),
          entry('France', parent: 'Monde'),
        ]),
      );

      expect(atlas.version, 'v1');
      expect(atlas.root!.id, const TerritoryId('Monde'));
      expect(atlas.childrenOf(const TerritoryId('Monde')).single.name, 'France');
    });

    test('le niveau est l’admin_level du serveur', () {
      final atlas = decodeTerritoryFile(
        fileOf([
          entry('a', level: 0),
          entry('b', level: 1),
          entry('c', level: 4),
          entry('d', level: 6),
          entry('e', level: 8),
          entry('f', level: 42),
        ]),
      );

      expect(
        [for (final id in 'abcdef'.split('')) atlas.find(TerritoryId(id))!.level],
        [
          TerritoryLevel.world,
          TerritoryLevel.continent,
          TerritoryLevel.region,
          TerritoryLevel.subregion,
          TerritoryLevel.locality,
          // Inconnu : dessiné comme les autres, libellé générique.
          TerritoryLevel.region,
        ],
      );
    });

    test('les anneaux à plat sont latitude puis longitude', () {
      final atlas = decodeTerritoryFile(
        fileOf([
          entry(
            'France',
            shape: [
              [
                [0, 0, 0, 10, 10, 10, 10, 0, 0, 0],
              ],
            ],
          ),
        ]),
      );

      final part = atlas.find(const TerritoryId('France'))!.parts.single;
      expect(part.outline[1], LatLng(0, 10));
      expect(part.holes, isEmpty);
    });

    test('les anneaux suivants sont des trous, et le doigt les respecte', () {
      final atlas = decodeTerritoryFile(
        fileOf([
          entry(
            'Enclavant',
            shape: [
              [
                [0, 0, 0, 10, 10, 10, 10, 0, 0, 0],
                [4, 4, 4, 6, 6, 6, 6, 4, 4, 4],
              ],
            ],
          ),
        ]),
      );

      final enclavant = atlas.find(const TerritoryId('Enclavant'))!;
      expect(enclavant.parts.single.holes, hasLength(1));
      expect(enclavant.holds(LatLng(5, 5)), isFalse);
      expect(enclavant.holds(LatLng(1, 1)), isTrue);
    });

    test('un territoire sans contour garde sa boîte', () {
      final atlas = decodeTerritoryFile(fileOf([entry('Monde', level: 0)]));

      expect(atlas.find(const TerritoryId('Monde'))!.parts, isEmpty);
    });
  });
}
