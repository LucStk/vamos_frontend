import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:test/test.dart';

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Un plan cartésien : la longitude est x, la latitude y.
final class _Projector implements SketchProjector {
  const _Projector();

  @override
  LatLng toLatLng(WorldOffset point) => LatLng(point.value.dy, point.value.dx);

  @override
  WorldOffset toWorld(LatLng point) =>
      WorldOffset(Offset(point.longitude, point.latitude));
}

final class _Reading implements PlanReading {
  _Reading([List<StoredSketch>? plans]) : keptPlans = plans ?? [];

  @override
  final List<StoredSketch> keptPlans;

  @override
  SketchProjector get projector => const _Projector();
}

final class _Spot extends SketchAnchor {
  const _Spot({required super.point});
}

const _anchor = _Spot(point: WorldOffset(Offset.zero));

StoredSketch _line(String id, double from, double to) =>
    StoredSketch.singleEdge(
      id: Id<StoredSketch>(id),
      startPoint: LatLng(0, from),
      points: [LatLng(0, to)],
      sources: const [StoredSpan(0, GeometrySource.drawn)],
      mobilities: const [StoredSpan(0, MobilityType.bike)],
      updatedAt: DateTime(2026, 12, 20),
    );

/// Fait passer [state] par [actions], dans l'ordre.
PlanStore _after(
  PlanStore state,
  List<PlanAction> actions, [
  PlanReading? read,
]) {
  for (final a in actions) {
    state = planTransition(state, a, read ?? _Reading())!.next;
  }
  return state;
}

void main() {
  final read = _Reading();

  test('ouvrir un tracé ouvre un tracé neuf, sans rien écrire', () {
    final t = planTransition(PlanStore.idle, const .start(_anchor), read)!;
    expect(t.next.draft, isNotNull);
    expect(t.opens, isTrue);
    expect(t.effects, isEmpty);
  });

  test('le doigt qui bouge ne demande rien au disque', () {
    final drawing = _after(PlanStore.idle, [const .start(_anchor)]);
    final t = planTransition(drawing, .extend(_w(1, 0)), read)!;
    expect(t.next.draft!.points, hasLength(1));
    expect(t.effects, isEmpty);
  });

  test('le doigt levé demande de garder le tracé tel qu\'il est', () {
    final drawing = _after(PlanStore.idle, [
      const .start(_anchor),
      .extend(_w(1, 0)),
      .extend(_w(2, 0)),
    ]);
    final t = planTransition(drawing, const .release(), read)!;
    final keep = t.effects.single as KeepDraft;
    expect(keep.draft, same(t.next.draft));
  });

  test('lever le doigt sans rien tracer ne garde rien', () {
    final t = planTransition(PlanStore.idle, const .release(), read)!;
    expect(t.next, same(PlanStore.idle));
    expect(t.effects, isEmpty);
  });

  test('effacer oublie ce qui était gardé, là où il l\'était', () {
    const at = (planId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e'));
    final kept = _after(PlanStore.idle, [
      const .start(_anchor),
      const .targetedAt(at),
    ]);
    final t = planTransition(kept, const .clear(), read)!;
    expect(t.next.draft, isNull);
    expect((t.effects.single as ForgetDraft).at, at);
  });

  test('une ligne sans point est refusée', () {
    expect(
      planTransition(
        PlanStore.idle,
        .drawLine(from: _w(0, 0), joints: const []),
        read,
      ),
      isNull,
    );
  });

  test('une ligne s\'écrit en latitudes, dans la mobilité du crayon', () {
    final bike = _after(PlanStore.idle, [
      const .chooseMobility(MobilityType.bike),
    ]);
    final t = planTransition(
      bike,
      .drawLine(from: _w(0, 0), joints: [_w(1, 2)]),
      read,
    )!;
    final write = (t.effects.single as RecordWrite).write as WriteDrawnLine;
    expect(write.start, const LatLng(0, 0));
    expect(write.points, [const LatLng(2, 1)]);
    expect(write.mobility, MobilityType.bike);
  });

  test('changer de mobilité sur un tracé gardé attend les écritures', () {
    final drawn = _after(PlanStore.idle, [
      const .start(_anchor),
      .extend(_w(1, 0)),
      .extend(_w(2, 0)),
      const .release(),
    ]);
    final t = planTransition(
      drawn,
      const .chooseMobility(MobilityType.train),
      read,
    )!;
    expect(t.next, same(drawn));
    final later = t.effects.single as AfterWrites;
    expect((later.action as PlanReopenIn).type, MobilityType.train);
  });

  group('calques', () {
    final plans = _Reading([
      _line('a', 0, 1),
      _line('b', 1, 2),
      _line('far', 5, 6),
    ]);

    test('des calques bout à bout se fondent', () {
      final t = planTransition(
        PlanStore.idle,
        const .mergeAll([Id('a'), Id('b')]),
        plans,
      )!;
      expect((t.effects.single as RecordWrite).write, isA<WriteMergeAll>());
    });

    test('un calque qui ne touche pas les autres est refusé', () {
      expect(
        planTransition(
          PlanStore.idle,
          const .mergeAll([Id('a'), Id('far')]),
          plans,
        ),
        isNull,
      );
      expect(
        planTransition(
          PlanStore.idle,
          const .mergeInto(Id('far'), Id('a')),
          plans,
        ),
        isNull,
      );
    });

    test('supprimer le calque du tracé en cours oublie le tracé', () {
      const at = (planId: Id<StoredSketch>('a'), edgeId: Id<StoredEdge>('e'));
      final kept = _after(PlanStore.idle, [
        const .start(_anchor),
        const .targetedAt(at),
      ]);
      final t = planTransition(kept, .dropPlan(const Id('a')), plans)!;
      expect(t.next.draft, isNull);
      final write = (t.effects.single as RecordWrite).write as WriteRemoval;
      expect(write.planIds, [const Id<StoredSketch>('a')]);
    });

    test('rien à supprimer est refusé', () {
      expect(
        planTransition(PlanStore.idle, const .dropPlans([]), plans),
        isNull,
      );
    });
  });

  group('gomme', () {
    test('lever la gomme sans coup de gomme est refusé', () {
      expect(planTransition(PlanStore.idle, const .endRub(), read), isNull);
      expect(planTransition(PlanStore.idle, const .cancelRub(), read), isNull);
    });

    test('un coup de gomme qui efface va sur le disque au lever', () {
      final plans = _Reading([
        StoredSketch.singleEdge(
          id: const Id('a'),
          startPoint: const LatLng(0, 0),
          points: const [LatLng(0, 1), LatLng(0, 2)],
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.bike)],
          updatedAt: DateTime(2026, 12, 20),
        ),
      ]);
      final rubbing = _after(PlanStore.idle, [
        .rubThrough([_w(1, 0)], radius: 0.1),
      ], plans);
      expect(rubbing.rub!.changed, isTrue);

      final t = planTransition(rubbing, const .endRub(), plans)!;
      expect(t.next.rub!.last, isNull);
      expect(t.effects.single, isA<CommitRub>());
    });
  });
}
