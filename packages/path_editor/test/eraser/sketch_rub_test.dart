import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:path_editor/path_editor.dart';

Id<StoredNode> _n(String id) => Id<StoredNode>(id);
Id<StoredEdge> _e(String id) => Id<StoredEdge>(id);

/// Un point de la ligne y = 0, à l'abscisse [x].
LatLng _p(double x, [double y = 0]) => LatLng(y, x);

/// Un tracé cartésien, comme dans les tests de l'éditeur.
WorldOffset _world(LatLng p) => WorldOffset(Offset(p.longitude, p.latitude));

WorldOffset _w(double x, [double y = 0]) => WorldOffset(Offset(x, y));

/// Un calque : son départ en x = 0, quatre points intérieurs (x = 1 à 4),
/// un bout libre en x = 5. Dessiné jusqu'au sommet 3, recalé ensuite.
StoredSketch _line() => StoredSketch(
  id: Id<StoredSketch>('p'),
  nodes: [
    StoredNode(id: _n('a'), point: _p(0)),
    StoredNode(id: _n('b'), point: _p(5)),
  ],
  edges: [
    StoredEdge(
      id: _e('e'),
      from: _n('a'),
      to: _n('b'),
      points: [_p(1), _p(2), _p(3), _p(4)],
      sources: const [
        StoredSpan(0, GeometrySource.drawn),
        StoredSpan(3, GeometrySource.matched),
      ],
      mobilities: const [StoredSpan(0, MobilityType.bike)],
    ),
  ],
  updatedAt: DateTime.utc(2026, 12, 8),
);

bool Function(LatLng) _only(List<LatLng> points) => points.contains;

void main() {
  group('gommer un tracé', () {
    test('rien de touché, le même tracé', () {
      final sketch = _line();
      expect(sketch.rubbedOut(_only([_p(9)])), same(sketch));
    });

    test('le départ ne se gomme pas', () {
      expect(_line().rubbablePoints, isNot(contains(_p(0))));
      expect(
        _line().rubbablePoints,
        containsAll([_p(1), _p(2), _p(3), _p(4), _p(5)]),
      );
    });

    test('au milieu, le trou se recoud', () {
      final edge = _line().rubbedOut(_only([_p(2)]))!.edges.single;
      expect(edge.points, [_p(1), _p(3), _p(4)]);
      // Les sommets gardés sont 0, 1, 3, 4, 5 : le recalage commence à
      // l'ancien sommet 3, devenu le 2.
      expect(edge.sources, const [
        StoredSpan(0, GeometrySource.drawn),
        StoredSpan(2, GeometrySource.matched),
      ]);
    });

    test('le segment recousu garde la valeur de celui d\'où il part', () {
      // Les sommets 2 à 4 s'en vont : le segment 1 → 5 part du sommet 1,
      // dessiné, et le recalage disparaît avec eux.
      final edge = _line()
          .rubbedOut(_only([_p(2), _p(3), _p(4)]))!
          .edges
          .single;
      expect(edge.points, [_p(1)]);
      expect(edge.sources, const [StoredSpan(0, GeometrySource.drawn)]);
    });

    test('un bout libre gommé recule jusqu\'au dernier point gardé', () {
      final sketch = _line().rubbedOut(_only([_p(4), _p(5)]))!;
      final edge = sketch.edges.single;
      expect(sketch.node(edge.to).point, _p(3));
      expect(edge.points, [_p(1), _p(2)]);
    });

    test('tout gommé, il ne reste rien', () {
      expect(
        _line().rubbedOut(_only([_p(1), _p(2), _p(3), _p(4), _p(5)])),
        isNull,
      );
    });
  });

  group('un coup de gomme', () {
    test('efface ce que le doigt frôle, à l\'écran seulement', () {
      final sketch = _line();
      final rub = SketchRub.over([sketch], _world).rubbedTo(_w(2), radius: 0.1);

      expect(rub.changed, isTrue);
      expect(rub.before.single, same(sketch));
      expect(rub.shown.single.edges.single.points, [_p(1), _p(3), _p(4)]);
    });

    test('suit le chemin du doigt, pas seulement ses points', () {
      // Deux positions du doigt, de x = 1,5 à x = 3,5 : 2 et 3 sont sur le
      // chemin, sans qu'aucune position ne tombe dessus.
      final rub = SketchRub.over([
        _line(),
      ], _world).rubbedTo(_w(1.5), radius: 0.1).rubbedTo(_w(3.5), radius: 0.1);
      expect(rub.shown.single.edges.single.points, [_p(1), _p(4)]);
    });

    test('le doigt levé, le geste suivant repart de là où il est posé', () {
      final lifted = SketchRub.over([
        _line(),
      ], _world).rubbedTo(_w(1.5), radius: 0.1).lifted();
      expect(lifted.last, isNull);
      // Un premier point sans chemin derrière lui : rien entre 1,5 et 3,5.
      final next = lifted.rubbedTo(_w(3.5), radius: 0.1);
      expect(next.changed, isFalse);
    });

    test('le tracé qui n\'a plus rien disparaît de ce qui est montré', () {
      final rub = SketchRub.over([
        _line(),
      ], _world).rubbedTo(_w(0.5), radius: 0.1).rubbedTo(_w(5.5), radius: 0.1);
      expect(rub.shown, isEmpty);
    });
  });

  group("l'historique", () {
    SketchStep step(String name) => SketchStep.between(const [], [
      StoredSketch.fromJson({..._line().toJson(), 'title': name}),
    ]);

    test('annuler puis rétablir rend le même pas', () {
      final a = step('a');
      final h = const EditHistory<SketchStep>.empty().recorded(a);
      expect(h.canUndo, isTrue);
      expect(h.toUndo, same(a));

      final undone = h.undone();
      expect(undone.canUndo, isFalse);
      expect(undone.toRedo, same(a));
      expect(undone.redone().toUndo, same(a));
    });

    test('un pas ne retient que les tracés qui ont changé', () {
      final kept = _line();
      final retitled = StoredSketch.fromJson({...kept.toJson(), 'title': 'x'});
      final added = StoredSketch.fromJson({...kept.toJson(), 'id': 'neuf'});
      // Même tracé, autre date : rien n'a changé.
      final touched = StoredSketch.fromJson({
        ...kept.toJson(),
        'updatedAt': DateTime.utc(2030).toIso8601String(),
      });

      expect(SketchStep.between([kept], [touched]).isEmpty, isTrue);

      final step = SketchStep.between([kept], [retitled, added]);
      expect(step.changes, hasLength(2));
      final created = step.changes.singleWhere((c) => c.before == null);
      expect(created.after, same(added));
      final edited = step.changes.singleWhere((c) => c.before != null);
      expect(edited.side(back: true), same(kept));
      expect(edited.side(back: false), same(retitled));
    });

    test('un geste neuf efface ce qui était annulé', () {
      final h = const EditHistory<SketchStep>.empty()
          .recorded(step('a'))
          .undone()
          .recorded(step('b'));
      expect(h.canRedo, isFalse);
    });

    test('les gestes les plus anciens s\'oublient', () {
      var h = const EditHistory<SketchStep>.empty();
      final first = step('premier');
      h = h.recorded(first);
      for (var i = 0; i < EditHistory.limit; i++) {
        h = h.recorded(step('$i'));
      }
      for (var i = 0; i < EditHistory.limit; i++) {
        expect(h.toUndo, isNot(same(first)));
        h = h.undone();
      }
      expect(h.canUndo, isFalse);
    });
  });
}
