import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Les positions d'un tracé, comparables entre elles : `WorldOffset` n'a pas
/// d'égalité de valeur, mais l'`Offset` qu'il porte en a une.
List<Offset> _at(SketchDraft draft) => [
  for (final p in draft.points) p.value,
];

List<Offset> _offsets(List<WorldOffset> points) => [
  for (final p in points) p.value,
];

/// Une ancre sur l'arrivée de la route, à l'origine du repère.
const _anchor = RouteSketchAnchor(
  spot: RouteEndSpot(),
  point: WorldOffset(Offset.zero),
);

const _bike = MobilityType.bike;
const _train = MobilityType.train;
const _walk = MobilityType.walk;

/// Un tracé neuf, parti de l'arrivée.
SketchDraft _fresh() => SketchDraft(startAnchor: _anchor);

/// Un tracé rechargé du disque : quatre points, vélo puis train.
SketchDraft _restored() => SketchDraft.restored(
  startAnchor: _anchor,
  target: (planId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e')),
  points: [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)],
  sources: const [SketchSpan(0, GeometrySource.drawn)],
  mobilities: const [SketchSpan(0, _bike), SketchSpan(2, _train)],
);

/// Un geste complet : quelques points, puis le doigt qui se lève.
SketchDraft _stroke(
  SketchDraft draft,
  List<WorldOffset> points,
  MobilityType mobility,
) {
  var next = draft;
  for (final p in points) {
    next = next.extendStroke(p, mobility);
  }
  return next.endStroke();
}

void main() {
  group('un tracé neuf', () {
    test('un geste devient des points et une portion', () {
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);

      expect(_at(drawn), equals(_offsets([_w(1, 0), _w(2, 0)])));
      expect(drawn.mobilities, equals(const [SketchSpan(0, _bike)]));
      expect(drawn.sources, equals(const [SketchSpan(0, GeometrySource.drawn)]));
      // Rien n'est encore gardé : l'écriture choisira l'arête.
      expect(drawn.target, isNull);
      expect(drawn.hasSegment, isTrue);
    });

    test('un seul point ne fait pas de segment', () {
      expect(_stroke(_fresh(), [_w(1, 0)], _bike).hasSegment, isFalse);
    });

    test('la mobilité du geste est portée par son action', () {
      // Deux gestes, deux mobilités : deux portions.
      final first = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      final second = _stroke(first, [_w(3, 0)], _train);

      expect(
        second.mobilities,
        equals(const [SketchSpan(0, _bike), SketchSpan(2, _train)]),
      );
      // Et annuler le second rend exactement le premier.
      expect(_at(second.undo()), equals(_at(first)));
      expect(second.undo().mobilities, equals(first.mobilities));
    });

    test('un geste de même mobilité ne coupe pas de portion', () {
      final drawn = _stroke(
        _stroke(_fresh(), [_w(1, 0)], _bike),
        [_w(2, 0)],
        _bike,
      );
      expect(drawn.mobilities, equals(const [SketchSpan(0, _bike)]));
    });
  });

  group('un tracé repris du disque', () {
    test('garde son début quand on dessine la suite', () {
      // Le bug de ce matin : l'historique d'un tracé repris est vide, donc le
      // rejouer sans base l'effaçait au premier geste achevé.
      final longer = _stroke(_restored(), [_w(5, 0)], _train);

      expect(
        _at(longer),
        equals(_offsets([_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0), _w(5, 0)])),
      );
      // Même mobilité que la fin du tracé : pas de portion de plus.
      expect(longer.mobilities, equals(_restored().mobilities));
    });

    test('annuler le geste rend la base telle quelle', () {
      final longer = _stroke(_restored(), [_w(5, 0)], _walk);
      expect(_at(longer.undo()), equals(_at(_restored())));
      expect(longer.undo().mobilities, equals(_restored().mobilities));
    });

    test('effacer mord dans la base', () {
      final shorter = _restored().erase(3);
      expect(_at(shorter), equals(_offsets([_w(1, 0)])));
      expect(shorter.mobilities, equals(const [SketchSpan(0, _bike)]));
    });

    test('la suite dans une autre mobilité ouvre une portion', () {
      final longer = _stroke(_restored(), [_w(5, 0)], _walk);
      expect(
        longer.mobilities,
        equals(const [
          SketchSpan(0, _bike),
          SketchSpan(2, _train),
          SketchSpan(4, _walk),
        ]),
      );
    });

    test('il sait où il est gardé, et le dit à qui le réécrit', () {
      expect(_restored().target?.edgeId, Id<StoredEdge>('e'));
      final moved = _restored().targetedAt((
        planId: Id<StoredSketch>('p2'),
        edgeId: Id<StoredEdge>('e2'),
      ));
      expect(moved.target?.planId, Id<StoredSketch>('p2'));
    });

    test('deux tracés de même historique mais de base différente diffèrent', () {
      // Sans ça, un enregistrement pouvait être escamoté : le mode compare le
      // tracé d'avant et celui d'après pour savoir s'il a changé.
      final other = SketchDraft.restored(
        startAnchor: _anchor,
        target: (planId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e')),
        points: [_w(9, 0), _w(8, 0)],
        sources: const [SketchSpan(0, GeometrySource.drawn)],
        mobilities: const [SketchSpan(0, _bike)],
      );
      expect(other == _restored(), isFalse);
    });
  });

  group('le recalage', () {
    test('remplace le tracé par les portions recalées', () {
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      final snapped = drawn.snapped(const [
        SketchSection(
          points: [WorldOffset(Offset(10, 0)), WorldOffset(Offset(11, 0))],
          source: GeometrySource.matched,
        ),
      ], _bike);

      expect(_at(snapped), equals(_offsets([_w(10, 0), _w(11, 0)])));
      expect(
        snapped.sources,
        equals(const [SketchSpan(0, GeometrySource.matched)]),
      );
    });

    test('refuse un tracé qui change de mobilité', () {
      // Le recalage suit un seul réseau : il n'a pas de sens sur un tracé
      // moitié vélo, moitié train.
      final mixed = _stroke(
        _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike),
        [_w(3, 0)],
        _train,
      );
      expect(mixed.hasUniformMobility, isFalse);
      expect(mixed.snapped(const [], _bike), same(mixed));
    });
  });
}
