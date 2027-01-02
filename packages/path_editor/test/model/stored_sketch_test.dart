import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:path_editor/path_editor.dart';

/// Un calque passé par le disque : encodé en texte, relu, réencodé.
///
/// C'est le vrai aller-retour. Encoder en `Map` ne prouve rien si la Map
/// contient encore des `Id`, des `enum` ou des `DateTime` que `jsonEncode`
/// refuserait.
StoredSketch _throughDisk(StoredSketch sketch) => StoredSketch.fromJson(
  jsonDecode(jsonEncode(sketch.toJson())) as Map<String, Object?>,
);

final _updatedAt = DateTime.utc(2026, 12, 2, 19, 10, 0);

Id<StoredNode> _n(String id) => Id<StoredNode>(id);

/// Trois points intérieurs : la géométrie n'est pas le sujet ici.
List<LatLng> _interior() => [
  for (var i = 0; i < 3; i++) LatLng(43.31, 5.381 + i / 1000),
];

StoredEdge _edge({
  String from = 'a',
  String to = 'b',
  List<StoredSpan<GeometrySource>>? sources,
  List<StoredSpan<MobilityType>>? mobilities,
}) => StoredEdge(
  id: Id<StoredEdge>('only'),
  from: _n(from),
  to: _n(to),
  points: _interior(),
  sources: sources ?? const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: mobilities ?? const [StoredSpan(0, MobilityType.bike)],
);

/// Un calque : une ligne à vélo de cinq points (deux bouts, trois
/// intérieurs), dessinée puis recalée à partir du sommet 3.
StoredSketch _line() => StoredSketch(
  id: Id<StoredSketch>('01JF-un'),
  title: 'Jour 3',
  nodes: [
    StoredNode(id: _n('a'), point: const LatLng(43.30, 5.380)),
    StoredNode(id: _n('b'), point: const LatLng(43.32, 5.390)),
  ],
  edges: [
    _edge(
      sources: const [
        StoredSpan(0, GeometrySource.drawn),
        StoredSpan(3, GeometrySource.matched),
      ],
    ),
  ],
  updatedAt: _updatedAt,
);

/// Le calque en JSON, avec ses nœuds ou ses arêtes remplacés.
Map<String, Object?> _hacked({List<Object?>? nodes, List<Object?>? edges}) => {
  ..._line().toJson(),
  'nodes': ?nodes,
  'edges': ?edges,
};

Matcher get _refused => throwsA(isA<FormatException>());

void main() {
  test('un calque garde l\'itinéraire officiel dont il vient', () {
    final copy = StoredSketch.fromJson({
      ..._line().toJson(),
      'officialRoute': {
        'id': 'R201',
        'name': 'La Vélodyssée',
        'category': 'route:bicycle',
      },
    });
    final edge = copy.edge;
    for (final sketch in [
      _throughDisk(copy),
      copy.withEdge(edge),
      copy.rubbedOut((p) => p == edge.points[1])!,
      copy.withEdgeGeometry(
        edge,
        points: copy.line,
        sources: edge.sources,
        mobilities: edge.mobilities,
      ),
      copy.withSplicedEdge(
        edge,
        from: 1,
        to: 2,
        points: const [],
        sources: const [],
        mobilities: const [],
      ),
    ]) {
      expect(sketch.officialRoute?.id, 'R201');
      expect(sketch.officialRoute?.name, 'La Vélodyssée');
      expect(sketch.officialRoute?.category, 'route:bicycle');
    }
    expect(_throughDisk(_line()).officialRoute, isNull);
  });

  group('StoredSketch, une ligne', () {
    test('survit à un aller-retour par le disque', () {
      final sketch = _line();
      expect(_throughDisk(sketch).toJson(), equals(sketch.toJson()));
      expect(_throughDisk(sketch).title, 'Jour 3');
    });

    test('sa ligne, sa mobilité, et ses deux bouts', () {
      final sketch = _throughDisk(_line());
      expect(sketch.edge, sketch.edges.single);
      expect(sketch.mobility, MobilityType.bike);
      expect(sketch.line.length, sketch.edge.pointCount);
      expect(sketch.line.first, const LatLng(43.30, 5.380));
      expect(sketch.line.last, const LatLng(43.32, 5.390));
    });

    group('réécrire sa géométrie', () {
      /// Une géométrie neuve pour la ligne : quatre sommets.
      List<LatLng> fresh() => [
        const LatLng(44.0, 2.0),
        const LatLng(44.1, 2.1),
        const LatLng(44.2, 2.2),
        const LatLng(44.3, 2.3),
      ];

      test('les deux bouts suivent', () {
        final sketch = _line();
        final written = sketch.withEdgeGeometry(
          sketch.edge,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.train)],
        );
        expect(written.edge.pointCount, 4);
        expect(written.line, equals(fresh()));
        expect(written.mobility, MobilityType.train);
        expect(_throughDisk(written).toJson(), equals(written.toJson()));
      });

      test('refuse une ligne sans segment, ou de deux mobilités', () {
        final sketch = _line();
        expect(
          () => sketch.withEdgeGeometry(
            sketch.edge,
            points: [fresh().first],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
          ),
          _refused,
        );
        expect(
          () => sketch.withEdgeGeometry(
            sketch.edge,
            points: fresh(),
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [
              StoredSpan(0, MobilityType.walk),
              StoredSpan(2, MobilityType.bike),
            ],
          ),
          _refused,
        );
      });
    });

    group('un redessin remplace une portion', () {
      /// Deux points neufs, reconnaissables.
      List<LatLng> fresh() => [
        const LatLng(10.1, 10.1),
        const LatLng(10.2, 10.2),
      ];

      /// Le redessin de la portion [from]..[to] : cinq sommets, dessinés puis
      /// recalés à partir du sommet 3. Le trait neuf est dessiné, à vélo.
      StoredSketch spliced(int from, int to, {List<LatLng>? points}) {
        final sketch = _line();
        final empty = points != null && points.isEmpty;
        return sketch.withSplicedEdge(
          sketch.edge,
          from: from,
          to: to,
          points: points ?? fresh(),
          sources: empty
              ? const []
              : const [StoredSpan(0, GeometrySource.gpsRecorded)],
          mobilities: empty
              ? const []
              : const [StoredSpan(0, MobilityType.bike)],
        );
      }

      test('les deux bornes restent, ce qui est entre elles est remplacé', () {
        final edge = spliced(1, 3).edge;

        // Le sommet 2 s'en va, deux neufs le remplacent : un de plus.
        expect(edge.pointCount, 6);
        expect(edge.points.first, _interior().first);
        expect(edge.points[1], const LatLng(10.1, 10.1));
        expect(edge.points[2], const LatLng(10.2, 10.2));
        expect(edge.points.last, _interior().last);

        // La portion du trait neuf part du sommet où il commence, et ce qui
        // suivait retrouve sa provenance, décalée d'autant.
        expect(
          edge.sources,
          equals(const [
            StoredSpan(0, GeometrySource.drawn),
            StoredSpan(1, GeometrySource.gpsRecorded),
            StoredSpan(4, GeometrySource.matched),
          ]),
        );
        // Une seule mobilité, toujours.
        expect(
          edge.mobilities,
          equals(const [StoredSpan(0, MobilityType.bike)]),
        );
      });

      test("depuis le premier bout, la ligne repart du trait neuf", () {
        final edge = spliced(0, 2).edge;
        expect(
          edge.sources,
          equals(const [
            StoredSpan(0, GeometrySource.gpsRecorded),
            StoredSpan(3, GeometrySource.drawn),
            StoredSpan(4, GeometrySource.matched),
          ]),
        );
      });

      test("jusqu'au dernier bout, rien ne traîne après le trait", () {
        final edge = spliced(2, 4).edge;
        expect(
          edge.sources,
          equals(const [
            StoredSpan(0, GeometrySource.drawn),
            StoredSpan(2, GeometrySource.gpsRecorded),
          ]),
        );
        // Une portion sur le dernier sommet ne couvrirait aucun segment.
        expect(edge.sources.last.startIndex, lessThan(edge.pointCount - 1));
      });

      test('sans point neuf, le début est recousu à la fin', () {
        final edge = spliced(1, 3, points: const []).edge;

        // Le sommet du milieu s'en va, et le segment recousu garde la valeur
        // qui le couvrait.
        expect(edge.pointCount, 4);
        expect(
          edge.sources,
          equals(const [
            StoredSpan(0, GeometrySource.drawn),
            StoredSpan(2, GeometrySource.matched),
          ]),
        );
      });

      test('deux fois la même portion donne le même calque', () {
        final sketch = _line();
        StoredSketch redraw(StoredSketch of) => of.withSplicedEdge(
          // L'arête d'origine, pas celle du redessin précédent : c'est ce qui
          // permet d'écrire à chaque geste sans se recouper.
          sketch.edge,
          from: 1,
          to: 3,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.bike)],
        );

        final once = redraw(sketch);
        final twice = redraw(once);
        expect(twice.edge.points, once.edge.points);
        expect(twice.edge.sources, once.edge.sources);
      });

      test("refuse une portion hors de la ligne, ou qui n'en est pas une", () {
        expect(() => spliced(0, 5), _refused);
        expect(() => spliced(2, 2), _refused);
        expect(() => spliced(3, 1), _refused);
      });
    });

    group('refuse un enregistrement qui n\'est pas une ligne', () {
      Map<String, Object?> node(String id) => {
        'id': id,
        'point': {'lat': 1.0, 'lng': 2.0},
      };

      test('un nœud tenu par la route, ou par un autre calque', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              nodes: [
                {
                  'id': 'a',
                  'anchor': {'kind': 'end'},
                },
                node('b'),
              ],
            ),
          ),
          _refused,
        );
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              nodes: [
                {...node('a'), 'on': 'autre-calque'},
                node('b'),
              ],
            ),
          ),
          _refused,
        );
      });

      test('un nœud sans position', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              nodes: [
                {'id': 'a'},
                node('b'),
              ],
            ),
          ),
          _refused,
        );
      });

      test('plus de deux nœuds, ou plus d\'une arête', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(nodes: [node('a'), node('b'), node('c')]),
          ),
          _refused,
        );
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              nodes: [node('a'), node('b'), node('c')],
              edges: [
                _edge().toJson(),
                {..._edge(from: 'b', to: 'c').toJson(), 'id': 'deux'},
              ],
            ),
          ),
          _refused,
        );
      });

      test('une arête à rebours, ou bouclée sur son nœud', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [_edge(from: 'b', to: 'a').toJson()],
            ),
          ),
          _refused,
        );
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [_edge(from: 'a', to: 'a').toJson()],
            ),
          ),
          _refused,
        );
      });

      test('deux mobilités', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [
                _edge(
                  mobilities: const [
                    StoredSpan(0, MobilityType.bike),
                    StoredSpan(3, MobilityType.train),
                  ],
                ).toJson(),
              ],
            ),
          ),
          _refused,
        );
      });

      test('des portions qui violent leur invariant', () {
        Object? withSources(List<Map<String, Object?>> spans) =>
            StoredSketch.fromJson(
              _hacked(
                edges: [
                  {..._edge().toJson(), 'sources': spans},
                ],
              ),
            );

        // La première ne commence pas à 0.
        expect(
          () => withSources([
            {'at': 1, 'value': 'drawn'},
          ]),
          _refused,
        );
        // Indices non croissants.
        expect(
          () => withSources([
            {'at': 0, 'value': 'drawn'},
            {'at': 0, 'value': 'matched'},
          ]),
          _refused,
        );
        // Deux portions voisines de même valeur.
        expect(
          () => withSources([
            {'at': 0, 'value': 'drawn'},
            {'at': 2, 'value': 'drawn'},
          ]),
          _refused,
        );
        // Au-delà des points : l'arête en compte cinq, bouts compris.
        expect(
          () => withSources([
            {'at': 0, 'value': 'drawn'},
            {'at': 9, 'value': 'matched'},
          ]),
          _refused,
        );
        // Aucune portion.
        expect(() => withSources([]), _refused);
      });

      test('une valeur que cette version ne connaît pas', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [
                {
                  ..._edge().toJson(),
                  'mobilities': [
                    {'at': 0, 'value': 'téléportation'},
                  ],
                },
              ],
            ),
          ),
          _refused,
        );
      });

      test('un champ manquant', () {
        expect(
          () => StoredSketch.fromJson({..._line().toJson()}..remove('nodes')),
          _refused,
        );
      });
    });

    group('singleEdge, le calque d\'un tracé', () {
      final drawn = [
        const LatLng(43.31, 5.381),
        const LatLng(43.31, 5.382),
        const LatLng(43.31, 5.383),
      ];
      const startPoint = LatLng(43.30, 5.380);

      StoredSketch build({
        bool opensAtAnchor = false,
        List<StoredSpan<GeometrySource>>? sources,
      }) => StoredSketch.singleEdge(
        id: Id<StoredSketch>('sketch'),
        points: drawn,
        sources: sources ?? const [StoredSpan(0, GeometrySource.drawn)],
        mobilities: const [StoredSpan(0, MobilityType.bike)],
        startPoint: startPoint,
        opensAtAnchor: opensAtAnchor,
        updatedAt: _updatedAt,
      );

      test('deux bouts libres et une ligne', () {
        final sketch = build();
        expect(sketch.nodes.length, 2);
        expect(sketch.edges.length, 1);
        expect(sketch.nodes.first.point, startPoint);
        expect(sketch.nodes.last.point.longitude, closeTo(5.383, 1e-9));
      });

      test('le point de départ hors liste ajoute un point à la ligne', () {
        final edge = build().edge;
        // trois points dessinés + le départ devant
        expect(edge.pointCount, 4);
        // les nœuds portent les deux bouts
        expect(edge.points.length, 2);
      });

      test("le départ dans la liste n'en ajoute pas", () {
        final edge = build(opensAtAnchor: true).edge;
        expect(edge.pointCount, 3);
        expect(edge.points.length, 1);
      });

      test(
        'les portions se décalent avec le départ, la première reste à 0',
        () {
          final shifted = build(
            sources: const [
              StoredSpan(0, GeometrySource.drawn),
              StoredSpan(2, GeometrySource.matched),
            ],
          ).edge;
          // La première couvrait déjà le segment partant du départ.
          expect(shifted.sources, const [
            StoredSpan(0, GeometrySource.drawn),
            StoredSpan(3, GeometrySource.matched),
          ]);

          // Sans décalage, les deux indexations coïncident.
          final same = build(
            opensAtAnchor: true,
            sources: const [
              StoredSpan(0, GeometrySource.drawn),
              StoredSpan(2, GeometrySource.matched),
            ],
          ).edge;
          expect(same.sources.last.startIndex, 2);
        },
      );

      test('un tracé sans segment est refusé', () {
        expect(
          () => StoredSketch.singleEdge(
            id: Id<StoredSketch>('vide'),
            points: const [startPoint],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.bike)],
            startPoint: startPoint,
            opensAtAnchor: true,
            updatedAt: _updatedAt,
          ),
          _refused,
        );
      });

      test('sa ligne compte les deux bouts', () {
        final sketch = build();
        expect(sketch.line.length, sketch.edge.pointCount);
        expect(sketch.line.first, startPoint);
        expect(sketch.line.last.longitude, closeTo(5.383, 1e-9));
      });

      test('le chemin retour rend ce que le tampon avait donné', () {
        const given = [
          StoredSpan(0, GeometrySource.drawn),
          StoredSpan(2, GeometrySource.matched),
        ];

        // Départ hors liste : décalé à l'aller, remis à l'envers au retour.
        final shifted = build(sources: given);
        expect(shifted.edge.opensAtAnchor, isFalse);
        expect(shifted.edge.draftSources, equals(given));
        expect(shifted.draftPointsOf(shifted.edge).length, drawn.length);

        // Départ dans la liste : rien ne bouge, dans les deux sens.
        final same = build(opensAtAnchor: true, sources: given);
        expect(same.edge.opensAtAnchor, isTrue);
        expect(same.edge.draftSources, equals(given));
        expect(same.draftPointsOf(same.edge).length, drawn.length);
      });

      test('le drapeau survit au disque', () {
        expect(
          _throughDisk(build(opensAtAnchor: true)).edge.opensAtAnchor,
          isTrue,
        );
        expect(_throughDisk(build()).edge.opensAtAnchor, isFalse);
      });

      test('et il survit au disque', () {
        final sketch = build();
        expect(_throughDisk(sketch).toJson(), equals(sketch.toJson()));
      });
    });

    group('valeurs des portions', () {
      StoredSketch recorded() => StoredSketch(
        id: Id<StoredSketch>('01JF-gps'),
        nodes: _line().nodes,
        edges: [
          _edge(
            sources: const [
              StoredSpan(0, GeometrySource.drawn),
              StoredSpan(2, GeometrySource.gpsRecorded),
            ],
          ),
        ],
        updatedAt: _updatedAt,
      );

      List<Object?> sourceValues(Map<String, Object?> json) => [
        for (final s
            in ((json['edges']! as List).first
                    as Map<String, Object?>)['sources']!
                as List)
          (s as Map<String, Object?>)['value'],
      ];

      test('s\'écrivent comme les pistes de la route au serveur', () {
        expect(sourceValues(recorded().toJson()), ['drawn', 'gps_recorded']);
      });

      test('l\'ancienne écriture de l\'appareil se relit', () {
        final json =
            jsonDecode(jsonEncode(recorded().toJson())) as Map<String, Object?>;
        final edge = (json['edges']! as List).first as Map<String, Object?>;
        edge['sources'] = [
          {'at': 0, 'value': 'drawn'},
          {'at': 2, 'value': 'gpsRecorded'},
        ];
        expect(
          StoredSketch.fromJson(json).edge.sources,
          recorded().edge.sources,
        );
      });
    });
  });
}
