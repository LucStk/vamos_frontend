import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

Id<StoredNode> _n(String id) => Id<StoredNode>(id);
Id<StoredEdge> _e(String id) => Id<StoredEdge>(id);

/// Un point de la ligne y = 0, à l'abscisse [x].
LatLng _p(double x, [double y = 0]) => LatLng(y, x);

/// Un plan cartésien, comme dans les tests de l'éditeur.
WorldOffset _world(LatLng p) => WorldOffset(Offset(p.longitude, p.latitude));

WorldOffset _w(double x, [double y = 0]) => WorldOffset(Offset(x, y));

/// Un tracé d'un seul tenant : l'arrivée de la route, quatre points
/// intérieurs (x = 1 à 4), un bout libre en x = 5. À vélo jusqu'au sommet 3,
/// en train ensuite.
StoredSketch _line() => StoredSketch(
  id: Id<StoredSketch>('p'),
  nodes: [
    const StoredNode(id: Id<StoredNode>('a'), anchor: EndRouteAnchor()),
    StoredNode(id: _n('b'), point: _p(5)),
  ],
  edges: [
    StoredEdge(
      id: _e('e'),
      from: _n('a'),
      to: _n('b'),
      points: [_p(1), _p(2), _p(3), _p(4)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [
        StoredSpan(0, MobilityType.bike),
        StoredSpan(3, MobilityType.train),
      ],
    ),
  ],
  updatedAt: DateTime.utc(2026, 12, 8),
);

/// Une fourche libre en x = 3, et deux bouts : en haut (y = 1) et en bas.
///
///   a --e1--> j --up--> t1
///               --down--> t2
StoredSketch _fork() => StoredSketch(
  id: Id<StoredSketch>('f'),
  nodes: [
    const StoredNode(id: Id<StoredNode>('a'), anchor: EndRouteAnchor()),
    StoredNode(id: _n('j'), point: _p(3)),
    StoredNode(id: _n('t1'), point: _p(5, 1)),
    StoredNode(id: _n('t2'), point: _p(5, -1)),
  ],
  edges: [
    StoredEdge(
      id: _e('e1'),
      from: _n('a'),
      to: _n('j'),
      points: [_p(1), _p(2)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [StoredSpan(0, MobilityType.walk)],
    ),
    StoredEdge(
      id: _e('up'),
      from: _n('j'),
      to: _n('t1'),
      points: [_p(4, 1)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [StoredSpan(0, MobilityType.walk)],
    ),
    StoredEdge(
      id: _e('down'),
      from: _n('j'),
      to: _n('t2'),
      points: [_p(4, -1)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [StoredSpan(0, MobilityType.walk)],
    ),
  ],
  updatedAt: DateTime.utc(2026, 12, 8),
);

bool Function(LatLng) _only(List<LatLng> points) => points.contains;

void main() {
  group('gommer un plan', () {
    test('rien de touché, le même plan', () {
      final plan = _line();
      expect(plan.rubbedOut(_only([_p(9)])), same(plan));
    });

    test('ni une ancre ni une jonction ne se gomment', () {
      expect(_fork().rubbablePoints, isNot(contains(_p(3))));
      expect(
        _fork().rubbablePoints,
        containsAll([_p(1), _p(2), _p(4, 1), _p(5, 1), _p(5, -1)]),
      );
    });

    test('au milieu, le trou se recoud', () {
      final edge = _line().rubbedOut(_only([_p(2)]))!.edges.single;
      expect(edge.points, [_p(1), _p(3), _p(4)]);
      // Les sommets gardés sont 0, 1, 3, 4, 5 : le train commence à l'ancien
      // sommet 3, devenu le 2.
      expect(edge.mobilities, const [
        StoredSpan(0, MobilityType.bike),
        StoredSpan(2, MobilityType.train),
      ]);
    });

    test('le segment recousu garde la valeur de celui d\'où il part', () {
      // Les sommets 2 à 4 s'en vont : le segment 1 → 5 part du sommet 1, à
      // vélo, et le train disparaît avec eux.
      final edge = _line()
          .rubbedOut(_only([_p(2), _p(3), _p(4)]))!
          .edges
          .single;
      expect(edge.points, [_p(1)]);
      expect(edge.mobilities, const [StoredSpan(0, MobilityType.bike)]);
    });

    test('un bout libre gommé recule jusqu\'au dernier point gardé', () {
      final plan = _line().rubbedOut(_only([_p(4), _p(5)]))!;
      final edge = plan.edges.single;
      expect(plan.node(edge.to).point, _p(3));
      expect(edge.points, [_p(1), _p(2)]);
    });

    test('tout gommé, il ne reste rien', () {
      expect(
        _line().rubbedOut(_only([_p(1), _p(2), _p(3), _p(4), _p(5)])),
        isNull,
      );
    });

    test('toute une branche gommée s\'en va, et son bout avec', () {
      final plan = _fork().rubbedOut(_only([_p(4, 1), _p(5, 1)]))!;
      // La fourche n'en est plus une : elle disparaît, et ses deux arêtes
      // n'en font plus qu'une.
      expect([for (final e in plan.edges) e.id], [_e('e1')]);
      expect([for (final n in plan.nodes) n.id], [_n('a'), _n('t2')]);
    });

    test('une arête vidée de ses points intérieurs reste droite', () {
      final plan = _fork().rubbedOut(_only([_p(1), _p(2)]))!;
      final edge = plan.edges.firstWhere((e) => e.id == _e('e1'));
      expect(edge.points, isEmpty);
      expect(edge.pointCount, 2);
    });
  });

  group('un coup de gomme', () {
    test('efface ce que le doigt frôle, à l\'écran seulement', () {
      final plan = _line();
      final rub = PlanRub.over([plan], _world).rubbedTo(_w(2), radius: 0.1);

      expect(rub.changed, isTrue);
      expect(rub.before.single, same(plan));
      expect(rub.shown.single.edges.single.points, [_p(1), _p(3), _p(4)]);
    });

    test('suit le chemin du doigt, pas seulement ses points', () {
      // Deux positions du doigt, de x = 1,5 à x = 3,5 : 2 et 3 sont sur le
      // chemin, sans qu'aucune position ne tombe dessus.
      final rub = PlanRub.over([_line()], _world)
          .rubbedTo(_w(1.5), radius: 0.1)
          .rubbedTo(_w(3.5), radius: 0.1);
      expect(rub.shown.single.edges.single.points, [_p(1), _p(4)]);
    });

    test('le doigt levé, le geste suivant repart de là où il est posé', () {
      final lifted = PlanRub.over([_line()], _world)
          .rubbedTo(_w(1.5), radius: 0.1)
          .lifted();
      expect(lifted.last, isNull);
      // Un premier point sans chemin derrière lui : rien entre 1,5 et 3,5.
      final next = lifted.rubbedTo(_w(3.5), radius: 0.1);
      expect(next.changed, isFalse);
    });

    test('le plan qui n\'a plus rien disparaît de ce qui est montré', () {
      final rub = PlanRub.over([_line()], _world)
          .rubbedTo(_w(0.5), radius: 0.1)
          .rubbedTo(_w(5.5), radius: 0.1);
      expect(rub.shown, isEmpty);
    });
  });

  group("l'historique", () {
    PlanStep step(String name) => PlanStep(
      before: const [],
      after: [StoredSketch.fromJson({..._line().toJson(), 'title': name})],
    );

    test('annuler puis rétablir rend le même pas', () {
      final a = step('a');
      final h = PlanHistory.empty.recorded(a);
      expect(h.canUndo, isTrue);
      expect(h.toUndo, same(a));

      final undone = h.undone();
      expect(undone.canUndo, isFalse);
      expect(undone.toRedo, same(a));
      expect(undone.redone().toUndo, same(a));
    });

    test('un geste neuf efface ce qui était annulé', () {
      final h = PlanHistory.empty
          .recorded(step('a'))
          .undone()
          .recorded(step('b'));
      expect(h.canRedo, isFalse);
    });

    test('les gestes les plus anciens s\'oublient', () {
      var h = PlanHistory.empty;
      final first = step('premier');
      h = h.recorded(first);
      for (var i = 0; i < PlanHistory.limit; i++) {
        h = h.recorded(step('$i'));
      }
      for (var i = 0; i < PlanHistory.limit; i++) {
        expect(h.toUndo, isNot(same(first)));
        h = h.undone();
      }
      expect(h.canUndo, isFalse);
    });
  });
}
