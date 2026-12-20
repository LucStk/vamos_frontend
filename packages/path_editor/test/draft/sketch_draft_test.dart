import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:path_editor/path_editor.dart';

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Les positions d'un tracé, comparables entre elles : `WorldOffset` n'a pas
/// d'égalité de valeur, mais l'`Offset` qu'il porte en a une.
List<Offset> _at(SketchDraft draft) => [for (final p in draft.points) p.value];

List<Offset> _offsets(List<WorldOffset> points) => [
  for (final p in points) p.value,
];

/// Une ancre sur l'arrivée de la route, à l'origine du repère.

/// Une ancre hors des tracés gardés : pour l'app, un point de la route.
final class _Spot extends SketchAnchor {
  const _Spot(this.name, {required super.point});

  final String name;

  @override
  bool operator ==(Object other) =>
      other is _Spot && other.name == name && other.point.value == point.value;

  @override
  int get hashCode => Object.hash(name, point.value);
}

const _anchor = _Spot('end', point: WorldOffset(Offset.zero));

const _bike = MobilityType.bike;
const _train = MobilityType.train;
const _walk = MobilityType.walk;

/// Un tracé neuf, parti de l'arrivée.
SketchDraft _fresh() => SketchDraft(startAnchor: _anchor);

/// Un tracé rechargé du disque : quatre points, vélo puis train.
SketchDraft _restored() => SketchDraft.restored(
  startAnchor: _anchor,
  target: (sketchId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e')),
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
      expect(
        drawn.sources,
        equals(const [SketchSpan(0, GeometrySource.drawn)]),
      );
      // Rien n'est encore gardé : l'écriture choisira l'arête.
      expect(drawn.target, isNull);
      expect(drawn.hasSegment, isTrue);
    });

    test("seule l'ancre qui ouvre le tracé ne fait pas de segment", () {
      // Parti de la route : l'ancre n'est pas dans les points, mais elle
      // ouvre la ligne envoyée — un point dessiné fait donc un segment.
      expect(_stroke(_fresh(), [_w(1, 0)], _bike).hasSegment, isTrue);

      // Parti de l'origine d'un voyage sans route : l'origine est dans les
      // points, et seule elle ne fait pas de segment.
      final opened = SketchDraft(startAnchor: _anchor, opensAtAnchor: true);
      expect(opened.hasSegment, isFalse);
      expect(_stroke(opened, [_w(1, 0)], _bike).hasSegment, isTrue);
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
      final drawn = _stroke(_stroke(_fresh(), [_w(1, 0)], _bike), [
        _w(2, 0),
      ], _bike);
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
        sketchId: Id<StoredSketch>('p2'),
        edgeId: Id<StoredEdge>('e2'),
      ));
      expect(moved.target?.sketchId, Id<StoredSketch>('p2'));
    });

    test(
      'deux tracés de même historique mais de base différente diffèrent',
      () {
        // Sans ça, un enregistrement pouvait être escamoté : le mode compare le
        // tracé d'avant et celui d'après pour savoir s'il a changé.
        final other = SketchDraft.restored(
          startAnchor: _anchor,
          target: (
            sketchId: Id<StoredSketch>('p'),
            edgeId: Id<StoredEdge>('e'),
          ),
          points: [_w(9, 0), _w(8, 0)],
          sources: const [SketchSpan(0, GeometrySource.drawn)],
          mobilities: const [SketchSpan(0, _bike)],
        );
        expect(other == _restored(), isFalse);
      },
    );
  });

  group("le point d'ouverture", () {
    test("survit à un effacement complet : c'est l'origine du voyage", () {
      final opened = _stroke(
        SketchDraft(startAnchor: _anchor, opensAtAnchor: true),
        [_w(1, 0), _w(2, 0)],
        _bike,
      );
      final erased = opened.erase(99);

      // Le voyage a une origine même sans route : le crayon doit pouvoir
      // repartir d'elle, pas d'ailleurs.
      expect(_at(erased), [Offset.zero]);
      expect(erased.hasSegment, isFalse);
      expect(erased.tip.value, Offset.zero);
    });

    test("quand il ne reste que lui, effacer ne change plus rien", () {
      final erased = _stroke(
        SketchDraft(startAnchor: _anchor, opensAtAnchor: true),
        [_w(1, 0)],
        _bike,
      ).erase(99);
      expect(erased.erase(99), same(erased));
    });

    test('un tracé qui ne part pas de lui se vide entièrement', () {
      // Parti de la route : l'ancre n'est pas dans les points, donc rien n'y
      // fait plancher.
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      expect(_at(drawn.erase(99)), isEmpty);
    });
  });

  group('une branche', () {
    test("part d'un autre tracé, et le dit", () {
      const onSketch = StoredSketchAnchor(
        sketchId: Id<StoredSketch>('p'),
        spot: SketchVertexSpot(edgeId: Id<StoredEdge>('e'), vertex: 2),
        point: WorldOffset(Offset(5, 0)),
      );
      final branch = SketchDraft(startAnchor: onSketch);
      expect(branch.isBranch, isTrue);
      // Le crayon est posé sur la fourche tant que rien n'est dessiné.
      expect(branch.tip.value, const Offset(5, 0));
      expect(_fresh().isBranch, isFalse);
    });
  });

  group('la portion en cours', () {
    test("d'un tracé neuf : tout, parti de l'ancre", () {
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      final run = drawn.lastRun;
      expect(run.from?.value, Offset.zero);
      expect(_offsets(run.points), equals(_offsets([_w(1, 0), _w(2, 0)])));
      expect(run.mobility, _bike);
    });

    test("d'un tracé ouvert par son ancre : elle est déjà dedans", () {
      final opened = _stroke(
        SketchDraft(startAnchor: _anchor, opensAtAnchor: true),
        [_w(1, 0)],
        _bike,
      );
      expect(opened.lastRun.from, isNull);
      expect(
        _offsets(opened.lastRun.points),
        equals(_offsets([_w(0, 0), _w(1, 0)])),
      );
    });

    test('le dernier trait seulement, parti du précédent', () {
      final mixed = _stroke(_stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike), [
        _w(3, 0),
        _w(4, 0),
      ], _train);
      final run = mixed.lastRun;
      expect(run.mobility, _train);
      expect(run.from?.value, const Offset(2, 0));
      expect(_offsets(run.points), equals(_offsets([_w(3, 0), _w(4, 0)])));
    });
  });

  group('le recalage', () {
    test('remplace la portion en cours par les portions recalées', () {
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      final snapped = drawn.snapped(const [
        SketchSection(
          points: [WorldOffset(Offset(10, 0)), WorldOffset(Offset(11, 0))],
          source: GeometrySource.matched,
        ),
      ]);

      expect(_at(snapped), equals(_offsets([_w(10, 0), _w(11, 0)])));
      expect(
        snapped.sources,
        equals(const [SketchSpan(0, GeometrySource.matched)]),
      );
      expect(snapped.mobilities, equals(const [SketchSpan(0, _bike)]));
    });

    test('laisse les portions précédentes intactes', () {
      // Le bug : recaler le trait en train repeignait tout le tracé en train,
      // et le collait aux rails jusqu'au premier point à vélo.
      final mixed = _stroke(_stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike), [
        _w(3, 0),
        _w(4, 0),
      ], _train);
      final snapped = mixed.snapped(const [
        SketchSection(
          points: [WorldOffset(Offset(30, 0))],
          source: GeometrySource.matched,
        ),
      ]);

      expect(_at(snapped), equals(_offsets([_w(1, 0), _w(2, 0), _w(30, 0)])));
      expect(
        snapped.mobilities,
        equals(const [SketchSpan(0, _bike), SketchSpan(2, _train)]),
      );
      expect(
        snapped.sources,
        equals(const [
          SketchSpan(0, GeometrySource.drawn),
          SketchSpan(2, GeometrySource.matched),
        ]),
      );
    });

    test("un recalage vide n'efface pas la portion", () {
      final drawn = _stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike);
      expect(drawn.snapped(const []), same(drawn));
    });

    test('annuler rend la portion telle qu\'elle était dessinée', () {
      final mixed = _stroke(_stroke(_fresh(), [_w(1, 0), _w(2, 0)], _bike), [
        _w(3, 0),
      ], _train);
      final snapped = mixed.snapped(const [
        SketchSection(
          points: [WorldOffset(Offset(30, 0))],
          source: GeometrySource.matched,
        ),
      ]);
      expect(_at(snapped.undo()), equals(_at(mixed)));
      expect(snapped.undo().mobilities, equals(mixed.mobilities));
    });
  });
}
