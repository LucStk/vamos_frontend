import 'dart:typed_data';

import 'package:tile_analysis/matching.dart';
import 'package:test/test.dart';

import 'support/mvt_encoder.dart';

void main() {
  group('ProtobufReader', () {
    test('lit les varints, petits et grands', () {
      for (final v in [0, 1, 127, 128, 300, 16384, 4294967301]) {
        final r = ProtobufReader(Uint8List.fromList(encodeVarint(v)));
        expect(r.readVarint(), v, reason: 'valeur $v');
        expect(r.hasMore, isFalse);
      }
    });

    test('lit un int64 négatif (10 octets)', () {
      // -1 en complément à deux sur 64 bits.
      final bytes = [
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0x01,
      ];
      expect(ProtobufReader(Uint8List.fromList(bytes)).readInt64(), -1);
      // -5
      final minus5 = [
        0xfb,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0xff,
        0x01,
      ];
      expect(ProtobufReader(Uint8List.fromList(minus5)).readInt64(), -5);
    });

    test('décode le zigzag', () {
      expect(zigZagDecode(0), 0);
      expect(zigZagDecode(1), -1);
      expect(zigZagDecode(2), 1);
      expect(zigZagDecode(3), -2);
      expect(zigZagDecode(4294967294), 2147483647);
      expect(zigZagDecode(4294967295), -2147483648);
    });
  });

  group('decodeMvt', () {
    final tile = encodeTile([
      const TestLayer('water', [
        TestFeature(
          type: 3,
          parts: [
            [0, 0, 10, 0, 10, 10],
          ],
          closed: true,
        ),
      ]),
      const TestLayer('transportation', [
        TestFeature(
          type: 2,
          parts: [
            [100, 200, 300, 200, 300, 400],
          ],
          properties: {'class': 'minor', 'oneway': 1, 'layer': -1},
        ),
        TestFeature(
          type: 2,
          parts: [
            [0, 0, 50, 50],
            [60, 60, 80, 80],
          ],
          properties: {
            'class': 'path',
            'subclass': 'cycleway',
            'access': false,
          },
        ),
        TestFeature(
          type: 1,
          parts: [
            [5, 5],
          ],
        ),
      ]),
    ]);

    test('ne garde que les couches et les types demandés', () {
      final layers = decodeMvt(
        tile,
        layers: const {'transportation'},
        geomTypes: const {MvtGeomType.lineString},
      );
      expect(layers, hasLength(1));
      expect(layers.single.name, 'transportation');
      expect(layers.single.extent, 4096);
      expect(layers.single.features, hasLength(2));
    });

    test('lit les attributs', () {
      final f = decodeMvt(
        tile,
        layers: const {'transportation'},
      ).single.features.first;
      expect(f.type, MvtGeomType.lineString);
      expect(f.properties['class'], 'minor');
      expect(f.properties['oneway'], 1);
      expect(f.properties['layer'], -1);
    });

    test('lit la géométrie, en plusieurs parties', () {
      final features = decodeMvt(
        tile,
        layers: const {'transportation'},
      ).single.features;
      expect(features[0].geometry.single, [100, 200, 300, 200, 300, 400]);
      expect(features[1].geometry, hasLength(2));
      expect(features[1].geometry[1], [60, 60, 80, 80]);
    });

    test('referme un polygone (ClosePath)', () {
      final ring = decodeMvt(
        tile,
        layers: const {'water'},
      ).single.features.single.geometry.single;
      expect(ring, [0, 0, 10, 0, 10, 10, 0, 0]);
    });
  });

  group('RoadAttributes', () {
    test('niveau, sens, accès', () {
      final a = RoadAttributes.fromProperties({
        'class': 'minor',
        'oneway': -1,
        'brunnel': 'bridge',
      });
      expect(a.level, 1);
      expect(a.oneway, -1);
      final rail = RoadAttributes.fromProperties({
        'class': 'rail',
        'subclass': 'rail',
        'service': 'yard',
      });
      expect(rail.service, 'yard');
      final b = RoadAttributes.fromProperties({
        'class': 'path',
        'subclass': 'cycleway',
        'access': false,
        'layer': -2,
      });
      expect(b.level, -2);
      expect(b.noAccess, isTrue);
    });

    test('coûts selon la mobilité', () {
      const motorway = RoadAttributes(roadClass: 'motorway');
      expect(roadCost(motorway, MatchMobility.bike).forward, isNull);
      expect(roadCost(motorway, MatchMobility.car).forward, 1.0);

      const cycleway = RoadAttributes(roadClass: 'path', subclass: 'cycleway');
      expect(roadCost(cycleway, MatchMobility.car).forward, isNull);
      expect(roadCost(cycleway, MatchMobility.bike).forward, lessThan(1));

      const oneway = RoadAttributes(roadClass: 'minor', oneway: 1);
      expect(roadCost(oneway, MatchMobility.car).backward, isNull);
      expect(roadCost(oneway, MatchMobility.bike).backward, greaterThan(1));
      expect(roadCost(oneway, MatchMobility.foot).backward, 1.0);

      const noBikes = RoadAttributes(roadClass: 'minor', bicycle: 'no');
      expect(roadCost(noBikes, MatchMobility.bike).forward, isNull);
    });

    test('train : les voies ferrées seulement', () {
      const rail = RoadAttributes(roadClass: 'rail', subclass: 'rail');
      const tram = RoadAttributes(roadClass: 'transit', subclass: 'tram');
      const siding = RoadAttributes(
        roadClass: 'rail',
        subclass: 'rail',
        service: 'siding',
      );
      const road = RoadAttributes(roadClass: 'primary');
      expect(roadCost(rail, MatchMobility.train).forward, 1.0);
      expect(roadCost(tram, MatchMobility.train).forward, 1.0);
      expect(roadCost(siding, MatchMobility.train).forward, 3.0);
      expect(roadCost(road, MatchMobility.train).forward, isNull);
      expect(roadCost(rail, MatchMobility.car).forward, isNull);
    });

    test('ferries : permis partout, seuls pour le bateau', () {
      const ferry = RoadAttributes(roadClass: 'ferry');
      for (final m in [
        MatchMobility.foot,
        MatchMobility.bike,
        MatchMobility.car,
        MatchMobility.bus,
      ]) {
        expect(roadCost(ferry, m).forward, 1.5, reason: '$m');
      }
      expect(roadCost(ferry, MatchMobility.boat).forward, 1.0);
      expect(
        roadCost(
          const RoadAttributes(roadClass: 'minor'),
          MatchMobility.boat,
        ).forward,
        isNull,
      );
    });

    test('bus : couloirs en priorité, sens uniques respectés', () {
      const busway = RoadAttributes(roadClass: 'busway');
      expect(roadCost(busway, MatchMobility.bus).forward, lessThan(1));
      expect(roadCost(busway, MatchMobility.car).forward, isNull);
      const oneway = RoadAttributes(roadClass: 'minor', oneway: 1);
      expect(roadCost(oneway, MatchMobility.bus).backward, isNull);
    });
  });
}
