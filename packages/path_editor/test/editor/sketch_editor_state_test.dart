import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:test/test.dart';
import 'package:path_editor/path_editor.dart';

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// `WorldOffset` n'a pas d'égalité de valeur ; l'`Offset` qu'il porte en a une.
List<Offset> _at(SketchEditorState e) => [
  for (final p in e.draft!.points) p.value,
];

List<MobilityType> _mobilities(SketchEditorState e) => [
  for (final s in e.draft!.mobilities) s.value,
];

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

const _elsewhere = _Spot('start', point: WorldOffset(Offset(9, 9)));

const _bike = MobilityType.bike;
const _train = MobilityType.train;

/// Un engine avec un tracé neuf parti de l'arrivée de la route.
SketchEditorState _started() => SketchEditorState.idle.startedAt(_anchor);

/// Un tracé gardé sur le disque : quatre points, vélo puis train.
SketchDraft _kept() => SketchDraft.restored(
  startAnchor: _anchor,
  target: (sketchId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e')),
  points: [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)],
  sources: const [SketchSpan(0, GeometrySource.drawn)],
  mobilities: const [SketchSpan(0, _bike), SketchSpan(2, _train)],
);

void main() {
  group('au repos', () {
    test('rien en cours, mobilité par défaut', () {
      const e = SketchEditorState.idle;
      expect(e.draft, isNull);
      expect(e.mobility, kDefaultMobility);
      expect(e.hasSegment, isFalse);
      expect(e.target, isNull);
    });

    test('les gestes qui demandent un tracé ne fabriquent rien', () {
      const e = SketchEditorState.idle;
      final failure = NotFoundFailure(resourceType: 'x', resourceId: 'y');
      final target = (
        sketchId: Id<StoredSketch>('p'),
        edgeId: Id<StoredEdge>('e'),
      );

      expect(e.grabbedAt(_w(1, 1)), same(e));
      expect(e.extended(_w(1, 1)), same(e));
      expect(e.released(), same(e));
      expect(e.appended([_w(1, 1)]), same(e));
      expect(e.erased(2), same(e));
      expect(e.detached(), same(e));
      expect(e.failing(failure), same(e));
      expect(e.targetedAt(target), same(e));
      expect(e.cleared(), same(e));
    });
  });

  group('ouvrir et oublier', () {
    test('startedAt ouvre un tracé ancré, sans cible', () {
      final e = _started();
      expect(e.draft!.startAnchor, _anchor);
      expect(e.draft!.target, isNull);
      expect(e.hasSegment, isFalse);
    });

    test('startedAt abandonne le tracé précédent', () {
      final first = SketchEditorState.idle.adopted(_kept());
      final second = first.startedAt(_elsewhere);
      expect(second.draft!.startAnchor, _elsewhere);
      // Le nouveau ne reprend pas l'arête de l'ancien : sinon il la
      // remplacerait au premier enregistrement.
      expect(second.draft!.target, isNull);
    });

    test("l'ancre qui ouvre le tracé ne fait pas un segment à elle seule", () {
      final e = SketchEditorState.idle.startedAt(_anchor, opensAtAnchor: true);
      expect(_at(e), [Offset.zero]);
      expect(e.hasSegment, isFalse);
      expect(e.appended([_w(1, 0)]).hasSegment, isTrue);
    });

    test('cleared oublie le tracé et garde la mobilité', () {
      final e = _started().choosing(_train).appended([_w(1, 0)]).cleared();
      expect(e.draft, isNull);
      expect(e.mobility, _train);
    });
  });

  group('dessiner', () {
    test('un trait est dessiné dans la mobilité en vigueur', () {
      final e = _started().choosing(_bike).extended(_w(1, 0)).released();
      expect(_at(e), [const Offset(1, 0)]);
      expect(_mobilities(e), [_bike]);
    });

    test('changer de mobilité ne coupe pas le trait en cours', () {
      final e = _started()
          .choosing(_bike)
          .extended(_w(1, 0))
          .choosing(_train)
          .extended(_w(2, 0))
          .released();
      expect(_at(e), [const Offset(1, 0), const Offset(2, 0)]);
      expect(_mobilities(e), [_bike]);
    });

    test('le trait suivant ouvre une portion dans la nouvelle mobilité', () {
      final e = _started()
          .choosing(_bike)
          .extended(_w(1, 0))
          .released()
          .choosing(_train)
          .extended(_w(2, 0))
          .released();
      expect(_mobilities(e), [_bike, _train]);
    });

    test('un geste levé devient une action annulable', () {
      final drawn = _started().extended(_w(1, 0)).released();
      expect(drawn.draft!.canUndo, isTrue);
      expect(drawn.draft!.undo().points, isEmpty);
    });

    test('released sans geste en cours ne change rien', () {
      final e = _started().extended(_w(1, 0)).released();
      expect(e.released(), same(e));
    });

    test('appended pose des points dans la mobilité en vigueur', () {
      final e = _started().choosing(_train).appended([_w(1, 0), _w(2, 0)]);
      expect(_at(e), [const Offset(1, 0), const Offset(2, 0)]);
      expect(_mobilities(e), [_train]);
    });
  });

  group("l'arrivée", () {
    test('extended accroche puis décroche', () {
      final held = _started().extended(_w(1, 0), endingAt: _elsewhere);
      expect(held.draft!.endAnchor, _elsewhere);
      // Pas d'ancre sous le doigt : le tracé va où le doigt est.
      expect(held.extended(_w(2, 0)).draft!.endAnchor, isNull);
    });
  });

  group('la mobilité du crayon', () {
    test('choosing garde le tracé', () {
      final drawn = _started().extended(_w(1, 0)).released();
      final chosen = drawn.choosing(_train);
      expect(chosen.mobility, _train);
      expect(chosen.draft, same(drawn.draft));
    });

    test('choisir la même ne change rien', () {
      final e = _started().choosing(_train);
      expect(e.choosing(_train), same(e));
    });

    test('semer pose la mobilité à défaut de choix', () {
      final seeded = SketchEditorState.idle.seeded(_train);
      expect(seeded.mobility, _train);
      // L'ouverture du voyage repasse à chaque retour à la lecture : elle ne
      // doit pas effacer un choix fait entre-temps.
      expect(seeded.choosing(_bike).seeded(_train).mobility, _bike);
    });

    test('semer rien ne change rien', () {
      const e = SketchEditorState.idle;
      expect(e.seeded(null), same(e));
      expect(e.mobility, kDefaultMobility);
    });

    test('adopter un tracé reprend la mobilité de sa dernière portion', () {
      final e = SketchEditorState.idle.choosing(_bike).adopted(_kept());
      expect(e.mobility, _train);
      expect(e.target, isNotNull);
    });
  });

  group('rien à écrire', () {
    test('une action sans effet rend le même engine', () {
      final e = _started().extended(_w(1, 0)).released();
      expect(e.erased(0), same(e));
    });

    test('reposer la même cible ne change rien', () {
      final e = SketchEditorState.idle.adopted(_kept());
      expect(e.targetedAt(e.target!), same(e));
    });
  });

  group('le trait parti d\'une arête gardée', () {
    test(
      'compte ses points sur l\'arête, puis retient qu\'il l\'a quittée',
      () {
        var e = _started().leavingFrom(2);
        expect(e.trail, (count: 0, position: 2.0, left: false, on: true));
        e = e.extended(_w(1, 0)).alongTrail(2.5);
        expect(e.trail, (count: 1, position: 2.5, left: false, on: true));
        e = e.extended(_w(2, 0)).offTrail();
        expect(e.trail, (count: 1, position: 2.5, left: true, on: false));
        // Parti, le doigt qui repasse sur l'arête ne compte plus : on sait
        // seulement qu'il y est.
        e = e.alongTrail(3);
        expect(e.trail, (count: 1, position: 2.5, left: true, on: true));
      },
    );

    test('survit aux gestes, pas à un tracé neuf ni à l\'oubli', () {
      final e = _started().leavingFrom(0).extended(_w(1, 0)).choosing(_bike);
      expect(e.trail, isNotNull);
      expect(e.startedAt(_elsewhere).trail, isNull);
      expect(e.cleared().trail, isNull);
      expect(e.adopted(_kept()).trail, isNull);
      expect(e.withoutTrail().trail, isNull);
    });

    test('sans trait suivi, rien à oublier', () {
      final e = _started();
      expect(e.withoutTrail(), same(e));
      expect(e.offTrail(), same(e));
    });
  });
}
