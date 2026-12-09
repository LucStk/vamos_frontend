import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

/// Un plan passé par le disque : encodé en texte, relu, réencodé.
///
/// C'est le vrai aller-retour. Encoder en `Map` ne prouve rien si la Map
/// contient encore des `Id`, des `enum` ou des `DateTime` que `jsonEncode`
/// refuserait.
StoredSketch _throughDisk(StoredSketch sketch) => StoredSketch.fromJson(
  jsonDecode(jsonEncode(sketch.toJson())) as Map<String, Object?>,
);

final _updatedAt = DateTime.utc(2026, 12, 2, 19, 10, 0);

/// Un tracé d'un seul tenant, ancré à l'arrivée de la route : cinq points
/// (deux nœuds, trois intérieurs) et deux portions de mobilité.
StoredSketch _single() => StoredSketch(
  id: Id<StoredSketch>('01JF-un'),
  nodes: [
    const StoredNode(id: Id<StoredNode>('a'), anchor: EndRouteAnchor()),
    StoredNode(id: _n('b'), point: const LatLng(45.1, 1.1)),
  ],
  edges: [
    _edge(
      'only',
      'a',
      'b',
      mobilities: const [
        StoredSpan(0, MobilityType.bike),
        StoredSpan(3, MobilityType.train),
      ],
    ),
  ],
  updatedAt: _updatedAt,
);

Id<StoredNode> _n(String id) => Id<StoredNode>(id);
Id<StoredEdge> _e(String id) => Id<StoredEdge>(id);

/// Trois points intérieurs : la géométrie n'est pas le sujet ici.
List<LatLng> _interior() => [
  for (var i = 0; i < 3; i++) LatLng(43.31, 5.381 + i / 1000),
];

StoredEdge _edge(
  String id,
  String from,
  String to, {
  String? title,
  List<StoredSpan<GeometrySource>>? sources,
  List<StoredSpan<MobilityType>>? mobilities,
}) => StoredEdge(
  id: _e(id),
  title: title,
  from: _n(from),
  to: _n(to),
  points: _interior(),
  sources: sources ?? const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: mobilities ?? const [StoredSpan(0, MobilityType.bike)],
);

/// Le cas que le graphe sert à représenter : une fourche au pied de la côte,
/// deux façons d'atteindre le même point, et une suite commune.
///
///        e2 « par la côte »
///   n0 --e1--> n1          n2 --e4--> n3
///                 e3 « contournement »
StoredSketch _diamond() => StoredSketch(
  id: Id<StoredSketch>('01JF-plan'),
  title: 'Jour 3',
  nodes: [
    const StoredNode(id: Id<StoredNode>('n0'), anchor: EndRouteAnchor()),
    StoredNode(id: _n('n1'), point: const LatLng(43.31, 5.39)),
    StoredNode(id: _n('n2'), point: const LatLng(43.33, 5.41)),
    StoredNode(
      id: _n('n3'),
      anchor: SectionAnchor(
        sectionId: SpanId('section-7'),
        position: const LatLng(43.35, 5.43),
      ),
    ),
  ],
  edges: [
    _edge('e1', 'n0', 'n1'),
    _edge(
      'e2',
      'n1',
      'n2',
      title: 'par la côte',
      sources: const [
        StoredSpan(0, GeometrySource.matched),
        StoredSpan(2, GeometrySource.drawn),
      ],
      mobilities: const [
        StoredSpan(0, MobilityType.bike),
        StoredSpan(3, MobilityType.train),
      ],
    ),
    _edge('e3', 'n1', 'n2', title: 'contournement'),
    _edge('e4', 'n2', 'n3'),
  ],
  updatedAt: _updatedAt,
);

/// Le plan du diamant, en JSON, avec ses nœuds ou ses arêtes remplacés.
Map<String, Object?> _hacked({List<Object?>? nodes, List<Object?>? edges}) => {
  ..._diamond().toJson(),
  'nodes': ?nodes,
  'edges': ?edges,
};

Matcher get _refused => throwsA(isA<FormatException>());

void main() {
  group('StoredSketch', () {
    test('survit à un aller-retour par le disque', () {
      final sketch = _diamond();
      expect(_throughDisk(sketch).toJson(), equals(sketch.toJson()));
    });

    test('deux arêtes partent du même nœud et arrivent au même', () {
      final back = _throughDisk(_diamond());
      final fromFork = back.edges.where((e) => e.from == _n('n1'));
      expect(fromFork.map((e) => e.title), ['par la côte', 'contournement']);
      expect(fromFork.every((e) => e.to == _n('n2')), isTrue);
      // La suite est partagée : une seule arête après la jonction.
      expect(back.edges.where((e) => e.from == _n('n2')).length, 1);
    });

    test('les nœuds portent leur position, ou leur ancre', () {
      final back = _throughDisk(_diamond());
      final fork = back.node(_n('n1'));
      expect(fork.point!.latitude, closeTo(43.31, 1e-9));
      expect(fork.point!.longitude, closeTo(5.39, 1e-9));
      expect(fork.isOnRoute, isFalse);

      expect(back.node(_n('n0')).anchor, isA<EndRouteAnchor>());
      expect(back.node(_n('n0')).point, isNull);

      // Une ancre de section garde son id ET sa position : le plan reste au bon
      // endroit même si la section a disparu de la route.
      final anchor = back.node(_n('n3')).anchor! as SectionAnchor;
      expect(anchor.sectionId.value, 'section-7');
      expect(anchor.position.latitude, closeTo(43.35, 1e-9));
      expect(back.routeNodes.map((n) => n.id), [_n('n0'), _n('n3')]);
    });

    test('la polyligne de chaque arête a bien pointCount points', () {
      final plan = _throughDisk(_diamond());
      for (final edge in plan.edges) {
        expect(
          plan.lineOf(edge, onRoute: (_) => const LatLng(0, 0)).length,
          edge.pointCount,
          reason: 'arête ${edge.id}',
        );
      }
    });

    test('les portions sont par arête, sur sa polyligne complète', () {
      final coast = _throughDisk(
        _diamond(),
      ).edges.firstWhere((e) => e.id == _e('e2'));
      // Trois points intérieurs, plus les deux nœuds.
      expect(coast.pointCount, 5);
      expect(coast.sources, equals(_diamond().edges[1].sources));
      expect(coast.mobilities, equals(_diamond().edges[1].mobilities));
      expect(coast.mobilities.last.value, MobilityType.train);
    });

    test('un plan réduit à une arête libre est valide', () {
      final sketch = StoredSketch(
        id: Id<StoredSketch>('01JF-simple'),
        nodes: [
          const StoredNode(id: Id<StoredNode>('a'), anchor: EndRouteAnchor()),
          StoredNode(id: _n('b'), point: const LatLng(45.1, 1.1)),
        ],
        edges: [_edge('only', 'a', 'b')],
        updatedAt: _updatedAt,
      );
      expect(_throughDisk(sketch).toJson(), equals(sketch.toJson()));
      expect(_throughDisk(sketch).title, isNull);
    });

    group('la route absorbe le début d\'une arête', () {
      StoredEdge only(StoredSketch plan) => plan.edges.single;

      test('ce qui reste commence à la coupe, portions décalées', () {
        final plan = _single();
        final rest = plan.withoutPrefix(only(plan), 2)!;

        // Cinq points moins les deux premiers : la coupe devient le nouveau
        // nœud de départ, qui reste ancré à l'arrivée de la route.
        expect(only(rest).pointCount, 3);
        expect(rest.node(only(rest).from).anchor, const EndRouteAnchor());
        expect(
          only(rest).mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(1, MobilityType.train),
          ]),
        );
        // Et il repasse par le disque comme n'importe quel plan.
        expect(_throughDisk(rest).toJson(), equals(rest.toJson()));
      });

      test('une portion entièrement absorbée disparaît', () {
        final plan = _single();
        final rest = plan.withoutPrefix(only(plan), 3)!;

        expect(only(rest).pointCount, 2);
        expect(
          only(rest).mobilities,
          equals(const [StoredSpan(0, MobilityType.train)]),
        );
      });

      test('le tracé absorbé en entier ne laisse pas de plan', () {
        final plan = _single();
        expect(plan.withoutPrefix(only(plan), 4), isNull);
      });

      test('ce qui reste n\'ouvre plus la route', () {
        final plan = _single();
        expect(only(plan.withoutPrefix(only(plan), 1)!).opensAtAnchor, isFalse);
      });

      test('refuse une coupe qui ne fait pas avancer la route', () {
        final plan = _single();
        expect(() => plan.withoutPrefix(only(plan), 0), _refused);
      });

      test('refuse une coupe au-delà de l\'arête', () {
        final plan = _single();
        expect(() => plan.withoutPrefix(only(plan), 5), _refused);
      });

      test('coupe dans un plan fourché sans toucher aux autres arêtes', () {
        final plan = _diamond();
        final rest = plan.withoutPrefix(plan.edges.first, 1)!;

        // Le bug : la coupe était refusée dès qu'un plan avait des branches,
        // donc la route avançait et le plan gardait son préfixe, dessiné
        // par-dessus elle.
        expect(rest.edges.length, plan.edges.length);
        expect(rest.nodes.length, plan.nodes.length);
        expect(_throughDisk(rest).toJson(), equals(rest.toJson()));
      });

      test('une arête absorbée en entier rend son bout à la route', () {
        // Le tracé, puis une branche greffée sur son dernier sommet : la
        // route avance jusqu'au bout du tracé.
        final plan = _single();
        final forked = plan
            .forkedAt(
              plan.edges.first,
              4,
              points: [
                const LatLng(43.4, 5.5),
                const LatLng(43.5, 5.6),
              ],
              sources: const [StoredSpan(0, GeometrySource.drawn)],
              mobilities: const [StoredSpan(0, MobilityType.walk)],
            )
            .plan;

        final rest = forked.withoutPrefix(
          forked.edges.firstWhere((e) => e.id == _e('only')),
          4,
        )!;

        // L'arête absorbée s'en va ; la branche reste, et part désormais de
        // l'arrivée de la route, qui s'arrête précisément là.
        expect(rest.edges.length, 1);
        expect(
          rest.node(rest.edges.single.from).anchor,
          const EndRouteAnchor(),
        );
        expect(rest.node(rest.edges.single.from).point, isNull);
        expect(_throughDisk(rest).toJson(), equals(rest.toJson()));
      });
    });

    group('la route rend ce qu\'elle abandonne', () {
      /// Une portion de route rendue : trois sommets, donc deux segments, et
      /// deux portions de modalité.
      List<LatLng> returned() => [
        for (var i = 0; i < 3; i++) LatLng(44.0, 2.0 + i / 1000),
      ];

      test('l\'arête s\'allonge par l\'avant, portions décalées', () {
        final plan = _single();
        final grown = plan.withPrefix(
          plan.edges.single,
          points: returned(),
          sources: const [StoredSpan(0, GeometrySource.computed)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
        );
        final edge = grown.edges.single;

        // Cinq points plus les deux segments rendus.
        expect(edge.pointCount, 7);
        // La coupe est le nouveau départ, toujours ancré à l'arrivée.
        expect(grown.node(edge.from).anchor, const EndRouteAnchor());
        // L'ancienne arrivée de la route est devenue un point intérieur.
        expect(edge.points.first, returned()[1]);
        expect(
          edge.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.walk),
            StoredSpan(2, MobilityType.bike),
            StoredSpan(5, MobilityType.train),
          ]),
        );
        expect(_throughDisk(grown).toJson(), equals(grown.toJson()));
      });

      test('une portion rendue de même modalité fusionne avec la suivante', () {
        final plan = _single();
        final grown = plan.withPrefix(
          plan.edges.single,
          points: returned(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          // Même modalité que le début de l'arête : une seule portion.
          mobilities: const [StoredSpan(0, MobilityType.bike)],
        );
        expect(
          grown.edges.single.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(5, MobilityType.train),
          ]),
        );
      });

      test('une portion rendue fait un plan quand rien ne prolongeait', () {
        final plan = StoredSketch.fromRoutePortion(
          id: Id<StoredSketch>('01JF-rendu'),
          points: returned(),
          sources: const [StoredSpan(0, GeometrySource.computed)],
          mobilities: const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(2, MobilityType.train),
          ],
          updatedAt: _updatedAt,
        );
        final edge = plan.edges.single;

        expect(edge.pointCount, 3);
        expect(plan.node(edge.from).anchor, const EndRouteAnchor());
        // L'autre bout est libre : c'est là que la route s'arrêtait.
        expect(plan.node(edge.to).point, returned().last);
        expect(_throughDisk(plan).toJson(), equals(plan.toJson()));
      });

      test('refuse une portion rendue sans segment', () {
        final plan = _single();
        expect(
          () => plan.withPrefix(
            plan.edges.single,
            points: [returned().first],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
          ),
          _refused,
        );
        expect(
          () => StoredSketch.fromRoutePortion(
            id: Id<StoredSketch>('01JF-vide'),
            points: [returned().first],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
            updatedAt: _updatedAt,
          ),
          _refused,
        );
      });

      test('refuse d\'allonger une arête dans un plan qui en a plusieurs', () {
        final plan = _diamond();
        expect(
          () => plan.withPrefix(
            plan.edges.first,
            points: returned(),
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
          ),
          _refused,
        );
      });
    });

    test('un plan se nomme, et son nom passe le disque', () {
      final named = _single().renamed('Par la côte');
      expect(named.title, 'Par la côte');
      expect(_throughDisk(named).title, 'Par la côte');
      // Et se dénomme : il n'a alors plus que son tracé pour se distinguer.
      expect(named.renamed(null).title, isNull);
    });

    group('réécrire une arête sans toucher au reste', () {
      /// Une géométrie neuve pour l'arête : quatre sommets.
      List<LatLng> fresh() => [
        const LatLng(44.0, 2.0),
        const LatLng(44.1, 2.1),
        const LatLng(44.2, 2.2),
        const LatLng(44.3, 2.3),
      ];

      test('la géométrie et le nœud d\'arrivée suivent', () {
        final plan = _single();
        final written = plan.withEdgeGeometry(
          plan.edges.single,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.train)],
        );
        final edge = written.edges.single;

        expect(edge.pointCount, 4);
        // Le départ étant ancré, c'est la route qui donne son point : la
        // polyligne est donc exactement la géométrie demandée.
        expect(
          written.lineOf(edge, onRoute: (_) => fresh().first),
          equals(fresh()),
        );
        // Le départ reste ancré : c'est l'ancre, pas un point qu'on déplace.
        expect(written.node(edge.from).anchor, const EndRouteAnchor());
        expect(written.node(edge.to).point, fresh().last);
        expect(_throughDisk(written).toJson(), equals(written.toJson()));
      });

      test('une arrivée rendue à la route perd son point', () {
        final plan = _single();
        final written = plan.withEdgeGeometry(
          plan.edges.single,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
          end: const EndRouteAnchor(),
        );
        final to = written.node(written.edges.single.to);
        expect(to.anchor, const EndRouteAnchor());
        expect(to.point, isNull);
      });

      test('les autres arêtes d\'un plan ne bougent pas', () {
        final plan = _diamond();
        // e4 finit sur un nœud que personne d'autre ne touche.
        final e4 = plan.edges.firstWhere((e) => e.id == _e('e4'));
        final written = plan.withEdgeGeometry(
          e4,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
        );
        for (final e in written.edges.where((e) => e.id != _e('e4'))) {
          expect(
            e.toJson(),
            equals(plan.edges.firstWhere((o) => o.id == e.id).toJson()),
          );
        }
      });

      test('refuse de déplacer un nœud partagé, et une arête sans segment', () {
        final plan = _diamond();
        // e2 et e3 se rejoignent sur n2 : le bouger bougerait l'autre.
        expect(
          () => plan.withEdgeGeometry(
            plan.edges.firstWhere((e) => e.id == _e('e2')),
            points: fresh(),
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
          ),
          _refused,
        );
        expect(
          () => _single().withEdgeGeometry(
            _single().edges.single,
            points: [fresh().first],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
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

      /// Le redessin de la portion [from]..[to] de l'arête d'un plan simple :
      /// cinq sommets, vélo puis train à partir du sommet 3.
      StoredSketch spliced(int from, int to, {List<LatLng>? points}) {
        final plan = _single();
        final empty = points != null && points.isEmpty;
        return plan.withSplicedEdge(
          plan.edges.single,
          from: from,
          to: to,
          points: points ?? fresh(),
          sources: empty
              ? const []
              : const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: empty
              ? const []
              : const [StoredSpan(0, MobilityType.walk)],
        );
      }

      test('les deux bornes restent, ce qui est entre elles est remplacé', () {
        final edge = spliced(1, 3).edges.single;

        // Le sommet 2 s'en va, deux neufs le remplacent : un de plus.
        expect(edge.pointCount, 6);
        expect(edge.points.first, _interior().first);
        expect(edge.points[1], const LatLng(10.1, 10.1));
        expect(edge.points[2], const LatLng(10.2, 10.2));
        expect(edge.points.last, _interior().last);

        // La portion du trait neuf part du sommet où il commence, et ce qui
        // suivait retrouve sa mobilité, décalée d'autant.
        expect(
          edge.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(1, MobilityType.walk),
            StoredSpan(4, MobilityType.train),
          ]),
        );
        // Tout était dessiné, tout l'est encore : une seule portion.
        expect(
          edge.sources,
          equals(const [StoredSpan(0, GeometrySource.drawn)]),
        );
      });

      test("depuis le nœud de départ, l'arête repart du trait neuf", () {
        final plan = spliced(0, 2);
        final edge = plan.edges.single;
        expect(
          edge.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.walk),
            StoredSpan(3, MobilityType.bike),
            StoredSpan(4, MobilityType.train),
          ]),
        );
        // Le nœud de départ n'a pas bougé : il est l'ancre, pas un point.
        expect(plan.node(edge.from).anchor, const EndRouteAnchor());
      });

      test("jusqu'au nœud d'arrivée, rien ne traîne après le trait", () {
        final edge = spliced(2, 4).edges.single;
        expect(
          edge.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(2, MobilityType.walk),
          ]),
        );
        // Une portion sur le dernier sommet ne couvrirait aucun segment.
        expect(edge.mobilities.last.startIndex, lessThan(edge.pointCount - 1));
      });

      test('sans point neuf, le début est recousu à la fin', () {
        final edge = spliced(1, 3, points: const []).edges.single;

        // Le sommet du milieu s'en va, et le segment recousu garde la valeur
        // qui le couvrait.
        expect(edge.pointCount, 4);
        expect(
          edge.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(2, MobilityType.train),
          ]),
        );
      });

      test('deux fois la même portion donne le même plan', () {
        final plan = _single();
        StoredSketch redraw(StoredSketch of) => of.withSplicedEdge(
          // L'arête d'origine, pas celle du redessin précédent : c'est ce qui
          // permet d'écrire à chaque geste sans se recouper.
          plan.edges.single,
          from: 1,
          to: 3,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
        );

        final once = redraw(plan);
        final twice = redraw(once);
        expect(twice.edges.single.points, once.edges.single.points);
        expect(twice.edges.single.mobilities, once.edges.single.mobilities);
      });

      test('le reste du plan ne bouge pas', () {
        final plan = _diamond();
        final after = plan.withSplicedEdge(
          plan.edges.first,
          from: 1,
          to: 2,
          points: fresh(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
        );
        expect(after.edges.length, plan.edges.length);
        expect(after.nodes.length, plan.nodes.length);
        expect(_throughDisk(after).toJson(), equals(after.toJson()));
      });

      test("refuse une portion hors de l'arête, ou qui n'en est pas une", () {
        expect(() => spliced(0, 5), _refused);
        expect(() => spliced(2, 2), _refused);
        expect(() => spliced(3, 1), _refused);
      });
    });

    group('un embranchement part d\'un sommet', () {
      /// La branche, son point de départ compris : trois sommets.
      List<LatLng> branch() => [
        _interior()[1],
        const LatLng(43.4, 5.5),
        const LatLng(43.5, 5.6),
      ];

      StoredSketch forked(int vertex, {StoredSketch? of}) {
        final plan = of ?? _single();
        return plan
            .forkedAt(
          plan.edges.first,
          vertex,
          points: branch(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
              title: 'Par la côte',
            )
            .plan;
      }

      test('au milieu, l\'arête est coupée et le sommet devient un nœud', () {
        final plan = forked(2);

        // Deux moitiés plus la branche ; le nœud de coupe en plus.
        expect(plan.edges.length, 3);
        expect(plan.nodes.length, 4);

        final first = plan.edges.firstWhere((e) => e.id == _e('only'));
        final second = plan.edges.firstWhere(
          (e) => e.id != _e('only') && e.title != 'Par la côte',
        );
        final fork = plan.edges.firstWhere((e) => e.title == 'Par la côte');

        // Cinq sommets coupés en deux : trois d'un côté, trois de l'autre,
        // celui de la coupe étant commun.
        expect(first.pointCount, 3);
        expect(second.pointCount, 3);
        expect(first.to, second.from);
        expect(fork.from, first.to);

        // Le nœud de coupe est là où le sommet était.
        expect(plan.node(first.to).point, _interior()[1]);

        // Les portions suivent la coupe.
        expect(
          first.mobilities,
          equals(const [StoredSpan(0, MobilityType.bike)]),
        );
        expect(
          second.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(1, MobilityType.train),
          ]),
        );
        expect(fork.pointCount, 3);
        expect(_throughDisk(plan).toJson(), equals(plan.toJson()));
      });

      test('au bout, la branche part du nœud qui y est déjà', () {
        final start = forked(0);
        expect(start.edges.length, 2); // rien n'est coupé
        expect(start.nodes.length, 3);
        expect(
          start.edges.firstWhere((e) => e.title == 'Par la côte').from,
          _n('a'),
        );

        final end = forked(4);
        expect(end.edges.length, 2);
        expect(
          end.edges.firstWhere((e) => e.title == 'Par la côte').from,
          _n('b'),
        );
      });

      test('une branche peut se rattacher à la route', () {
        final plan = _single();
        final result = plan.forkedAt(
          plan.edges.first,
          2,
          points: branch(),
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.walk)],
          end: const EndRouteAnchor(),
        );
        final forkedToRoute = result.plan;
        // L'arête rendue est bien la branche, pas une moitié de la coupe.
        final fork = forkedToRoute.edges.firstWhere(
          (e) => e.id == result.branch,
        );
        // Le bout est sur la route, donc sans position propre.
        expect(forkedToRoute.node(fork.to).anchor, const EndRouteAnchor());
        expect(forkedToRoute.node(fork.to).point, isNull);
      });

      test('un plan qui a déjà des arêtes se fourche aussi', () {
        final plan = _diamond();
        final forkedPlan = forked(1, of: plan);
        expect(forkedPlan.edges.length, plan.edges.length + 2);
        expect(_throughDisk(forkedPlan).toJson(), equals(forkedPlan.toJson()));
      });

      test('retirer la branche laisse son hôte intact', () {
        final plan = forked(2);
        final fork = plan.edges.firstWhere((e) => e.title == 'Par la côte');

        final rest = plan.withoutEdge(fork)!;
        expect(rest.edges.length, 2);
        expect(rest.edges.any((e) => e.title == 'Par la côte'), isFalse);
        // Le nœud de la fourche sert encore aux deux moitiés : il reste.
        expect(rest.nodes.length, 3);
        expect(_throughDisk(rest).toJson(), equals(rest.toJson()));
      });

      test('retirer la fin laisse le début et la branche', () {
        final plan = forked(2);
        final second = plan.edges.firstWhere(
          (e) => e.id != _e('only') && e.title != 'Par la côte',
        );

        final rest = plan.withoutEdge(second)!;
        expect(rest.edges.length, 2);
        expect(rest.edges.any((e) => e.title == 'Par la côte'), isTrue);
        // Le nœud d'arrivée de la moitié retirée ne sert plus à personne.
        expect(rest.nodes.length, 3);
      });

      test('retirer ce qui tient le plan à la route emporte le reste', () {
        final plan = forked(2);
        final first = plan.edges.firstWhere((e) => e.id == _e('only'));

        // La moitié qui part de la route s'en va : plus rien n'y touche, et
        // un plan qui ne touche pas la route ne peut plus y être ajouté.
        expect(plan.withoutEdge(first), isNull);
      });

      test('retirer la seule arête supprime le plan', () {
        final plan = _single();
        expect(plan.withoutEdge(plan.edges.single), isNull);
      });

      test('refuse un sommet hors de l\'arête, ou une branche sans segment', () {
        final plan = _single();
        expect(() => forked(5), _refused);
        expect(
          () => plan.forkedAt(
            plan.edges.first,
            2,
            points: [branch().first],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.walk)],
          ),
          _refused,
        );
      });
    });

    group('poser une mobilité sur une portion', () {
      test('coupe au milieu et reprend après', () {
        final plan = _single();
        // [0 vélo, 3 train] sur cinq sommets : le train devient marche de 1 à 2.
        final posed = plan.withMobility(
          plan.edges.single,
          from: 1,
          to: 2,
          mobility: MobilityType.walk,
        );
        expect(
          posed.edges.single.mobilities,
          equals(const [
            StoredSpan(0, MobilityType.bike),
            StoredSpan(1, MobilityType.walk),
            StoredSpan(2, MobilityType.bike),
            StoredSpan(3, MobilityType.train),
          ]),
        );
        expect(_throughDisk(posed).toJson(), equals(posed.toJson()));
      });

      test('une portion de la même mobilité que sa voisine fusionne', () {
        final plan = _single();
        // Le vélo s'étend sur ce qui était du train : une seule portion.
        final posed = plan.withMobility(
          plan.edges.single,
          from: 3,
          to: 4,
          mobility: MobilityType.bike,
        );
        expect(
          posed.edges.single.mobilities,
          equals(const [StoredSpan(0, MobilityType.bike)]),
        );
      });

      test('toute l\'arête ne garde qu\'une portion', () {
        final plan = _single();
        final posed = plan.withMobility(
          plan.edges.single,
          from: 0,
          to: 4,
          mobility: MobilityType.walk,
        );
        expect(
          posed.edges.single.mobilities,
          equals(const [StoredSpan(0, MobilityType.walk)]),
        );
      });

      test('les autres arêtes et le graphe ne bougent pas', () {
        final plan = _diamond();
        final edge = plan.edges.first;
        final posed = plan.withMobility(
          edge,
          from: 0,
          to: 1,
          mobility: MobilityType.train,
        );
        expect(posed.nodes.length, plan.nodes.length);
        expect(posed.edges.length, plan.edges.length);
        for (final e in posed.edges.where((e) => e.id != edge.id)) {
          expect(
            e.mobilities,
            equals(plan.edges.firstWhere((o) => o.id == e.id).mobilities),
          );
        }
      });

      test('refuse une portion vide ou hors de l\'arête', () {
        final plan = _single();
        final edge = plan.edges.single;
        expect(
          () => plan.withMobility(
            edge,
            from: 2,
            to: 2,
            mobility: MobilityType.walk,
          ),
          _refused,
        );
        expect(
          () => plan.withMobility(
            edge,
            from: 1,
            to: 9,
            mobility: MobilityType.walk,
          ),
          _refused,
        );
      });
    });

    group('refuse un enregistrement incohérent', () {
      test('une arête vers un nœud inconnu', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(edges: [_edge('x', 'n0', 'fantome').toJson()]),
          ),
          _refused,
        );
      });

      test('une arête bouclée sur son nœud', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(edges: [_edge('x', 'n0', 'n0').toJson()]),
          ),
          _refused,
        );
      });

      test('un nœud à la fois sur la route et libre, ou ni l\'un ni l\'autre', () {
        final both = {
          'id': 'n1',
          'anchor': {'kind': 'end'},
          'point': {'lat': 1.0, 'lng': 2.0},
        };
        expect(
          () => StoredSketch.fromJson(_hacked(nodes: [both])),
          _refused,
        );
        expect(
          () => StoredSketch.fromJson(_hacked(nodes: [{'id': 'n1'}])),
          _refused,
        );
      });

      test('aucun nœud sur la route', () {
        final floating = [
          {
            'id': 'n0',
            'point': {'lat': 1.0, 'lng': 2.0},
          },
          {
            'id': 'n1',
            'point': {'lat': 1.1, 'lng': 2.1},
          },
        ];
        expect(
          () => StoredSketch.fromJson(
            _hacked(nodes: floating, edges: [_edge('x', 'n0', 'n1').toJson()]),
          ),
          _refused,
        );
      });

      test('un plan qui tourne en rond', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [
                _edge('e1', 'n0', 'n1').toJson(),
                _edge('e2', 'n1', 'n2').toJson(),
                // n2 revient sur n1 : impossible à parcourir.
                _edge('e3', 'n2', 'n1').toJson(),
                _edge('e4', 'n2', 'n3').toJson(),
              ],
            ),
          ),
          _refused,
        );
      });

      test('un morceau détaché du reste', () {
        expect(
          () => StoredSketch.fromJson(
            // n2 et n3 ne sont plus reliés à n0/n1.
            _hacked(
              edges: [
                _edge('e1', 'n0', 'n1').toJson(),
                _edge('e4', 'n2', 'n3').toJson(),
              ],
            ),
          ),
          _refused,
        );
      });

      test('des ids en double', () {
        expect(
          () => StoredSketch.fromJson(
            _hacked(
              edges: [
                _edge('même', 'n0', 'n1').toJson(),
                _edge('même', 'n1', 'n2').toJson(),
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
                  {..._edge('e1', 'n0', 'n1').toJson(), 'sources': spans},
                  _edge('e2', 'n1', 'n2').toJson(),
                  _edge('e4', 'n2', 'n3').toJson(),
                ],
              ),
            );

        // La première ne commence pas à 0.
        expect(() => withSources([{'at': 1, 'value': 'drawn'}]), _refused);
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
        // Au-delà des points : l'arête en compte cinq, nœuds compris.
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
                  ..._edge('e1', 'n0', 'n1').toJson(),
                  'mobilities': [
                    {'at': 0, 'value': 'téléportation'},
                  ],
                },
                _edge('e2', 'n1', 'n2').toJson(),
                _edge('e4', 'n2', 'n3').toJson(),
              ],
            ),
          ),
          _refused,
        );
      });

      test('un champ manquant', () {
        expect(
          () => StoredSketch.fromJson({..._diamond().toJson()}..remove('nodes')),
          _refused,
        );
      });
    });

    group('singleEdge, le plan d\'un tracé sans fourche', () {
      final drawn = [
        const LatLng(43.31, 5.381),
        const LatLng(43.31, 5.382),
        const LatLng(43.31, 5.383),
      ];
      const anchorPoint = LatLng(43.30, 5.380);

      StoredSketch build({
        bool opensAtAnchor = false,
        RouteAnchor? end,
        List<StoredSpan<GeometrySource>>? sources,
      }) => StoredSketch.singleEdge(
        id: Id<StoredSketch>('plan'),
        points: drawn,
        sources: sources ?? const [StoredSpan(0, GeometrySource.drawn)],
        mobilities: const [StoredSpan(0, MobilityType.bike)],
        start: const EndRouteAnchor(),
        startPoint: anchorPoint,
        opensAtAnchor: opensAtAnchor,
        end: end,
        updatedAt: _updatedAt,
      );

      test('deux nœuds et une arête, le départ sur la route', () {
        final plan = build();
        expect(plan.nodes.length, 2);
        expect(plan.edges.length, 1);
        expect(plan.nodes.first.anchor, isA<EndRouteAnchor>());
        // Le dernier point dessiné devient un nœud libre.
        expect(plan.nodes.last.isOnRoute, isFalse);
        expect(plan.nodes.last.point!.longitude, closeTo(5.383, 1e-9));
      });

      test("l'ancre hors liste ajoute un point à la polyligne", () {
        final edge = build().edges.single;
        // trois points dessinés + l'ancre devant
        expect(edge.pointCount, 4);
        // les nœuds portent les deux bouts
        expect(edge.points.length, 2);
      });

      test("l'ancre dans la liste n'en ajoute pas", () {
        final edge = build(opensAtAnchor: true).edges.single;
        expect(edge.pointCount, 3);
        expect(edge.points.length, 1);
      });

      test('les portions se décalent avec l\'ancre, la première reste à 0', () {
        final shifted = build(
          sources: const [
            StoredSpan(0, GeometrySource.drawn),
            StoredSpan(2, GeometrySource.matched),
          ],
        ).edges.single;
        // La première couvrait déjà le segment partant de l'ancre.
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
        ).edges.single;
        expect(same.sources.last.startIndex, 2);
      });

      test('une arrivée sur la route devient un nœud ancré', () {
        final plan = build(
          end: SectionAnchor(
            sectionId: SpanId('s9'),
            position: const LatLng(43.32, 5.39),
          ),
        );
        expect(plan.nodes.last.anchor, isA<SectionAnchor>());
        expect(plan.nodes.last.point, isNull);
        expect(plan.routeNodes.length, 2);
      });

      test('un tracé sans segment est refusé', () {
        expect(
          () => StoredSketch.singleEdge(
            id: Id<StoredSketch>('vide'),
            points: const [anchorPoint],
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: const [StoredSpan(0, MobilityType.bike)],
            start: const EndRouteAnchor(),
            startPoint: anchorPoint,
            opensAtAnchor: true,
            updatedAt: _updatedAt,
          ),
          _refused,
        );
      });

      test('sa polyligne compte les deux nœuds', () {
        final plan = build();
        final line = plan.lineOf(
          plan.edges.single,
          onRoute: (_) => anchorPoint,
        );
        expect(line.length, plan.edges.single.pointCount);
        expect(line.first.longitude, closeTo(anchorPoint.longitude, 1e-9));
        expect(line.last.longitude, closeTo(5.383, 1e-9));
      });

      test('le chemin retour rend ce que le tampon avait donné', () {
        const given = [
          StoredSpan(0, GeometrySource.drawn),
          StoredSpan(2, GeometrySource.matched),
        ];

        // Ancre hors liste : décalée à l'aller, remise à l'envers au retour.
        final shifted = build(sources: given);
        expect(shifted.edges.single.opensAtAnchor, isFalse);
        expect(shifted.edges.single.draftSources, equals(given));
        expect(
          shifted.draftPointsOf(
            shifted.edges.single,
            onRoute: (_) => anchorPoint,
          ).length,
          drawn.length,
        );

        // Ancre dans la liste : rien ne bouge, dans les deux sens.
        final same = build(opensAtAnchor: true, sources: given);
        expect(same.edges.single.opensAtAnchor, isTrue);
        expect(same.edges.single.draftSources, equals(given));
        expect(
          same.draftPointsOf(
            same.edges.single,
            onRoute: (_) => anchorPoint,
          ).length,
          drawn.length,
        );
      });

      test('le drapeau survit au disque', () {
        expect(_throughDisk(build(opensAtAnchor: true)).edges.single.opensAtAnchor, isTrue);
        expect(_throughDisk(build()).edges.single.opensAtAnchor, isFalse);
      });

      test('et il survit au disque', () {
        final plan = build();
        expect(_throughDisk(plan).toJson(), equals(plan.toJson()));
      });
    });

    group('valeurs des portions', () {
      StoredSketch recorded() => StoredSketch(
        id: Id<StoredSketch>('01JF-gps'),
        nodes: _single().nodes,
        edges: [
          _edge(
            'only',
            'a',
            'b',
            sources: const [
              StoredSpan(0, GeometrySource.drawn),
              StoredSpan(2, GeometrySource.gpsRecorded),
            ],
          ),
        ],
        updatedAt: _updatedAt,
      );

      List<Object?> sourceValues(Map<String, Object?> json) => [
        for (final s in ((json['edges']! as List).first
                as Map<String, Object?>)['sources']! as List)
          (s as Map<String, Object?>)['value'],
      ];

      test('s\'écrivent comme les calques de la route au serveur', () {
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
          StoredSketch.fromJson(json).edges.single.sources,
          recorded().edges.single.sources,
        );
      });
    });
  });
}
