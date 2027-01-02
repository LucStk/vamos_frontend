import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart';
import 'package:test/test.dart';

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Un tracé cartésien : la longitude est x, la latitude y.
final class _Projector implements SketchProjector {
  const _Projector();

  @override
  LatLng toLatLng(WorldOffset point) => LatLng(point.value.dy, point.value.dx);

  @override
  WorldOffset toWorld(LatLng point) =>
      WorldOffset(Offset(point.longitude, point.latitude));
}

final class _Reading implements SketchReading {
  _Reading([List<StoredSketch>? sketches]) : keptSketches = sketches ?? [];

  @override
  final List<StoredSketch> keptSketches;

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
SketchEditorState _after(
  SketchEditorState state,
  List<SketchIntent> actions, [
  SketchReading? read,
]) {
  for (final a in actions) {
    state = sketchTransition(state, a, read ?? _Reading())!.next;
  }
  return state;
}

void main() {
  final read = _Reading();

  test('ouvrir un tracé ouvre un tracé neuf, sans rien écrire', () {
    final t = sketchTransition(
      SketchEditorState.idle,
      const .start(_anchor),
      read,
    )!;
    expect(t.next.draft, isNotNull);
    expect(t.opens, isTrue);
    expect(t.effects, isEmpty);
  });

  test('le doigt qui bouge ne demande rien au disque', () {
    final drawing = _after(SketchEditorState.idle, [const .start(_anchor)]);
    final t = sketchTransition(drawing, .extend(_w(1, 0)), read)!;
    expect(t.next.draft!.points, hasLength(1));
    expect(t.effects, isEmpty);
  });

  test('le doigt levé demande de garder le tracé tel qu\'il est', () {
    final drawing = _after(SketchEditorState.idle, [
      const .start(_anchor),
      .extend(_w(1, 0)),
      .extend(_w(2, 0)),
    ]);
    final t = sketchTransition(drawing, const .release(), read)!;
    final keep = t.effects.first as KeepDraft;
    expect(keep.draft, same(t.next.draft));
    // Puis annonce le trait, pour qui veut le recaler.
    expect((t.effects.last as StrokeDrawn).stroke.points, hasLength(2));
  });

  test('lever le doigt sans rien tracer ne garde rien', () {
    final t = sketchTransition(SketchEditorState.idle, const .release(), read)!;
    expect(t.next, same(SketchEditorState.idle));
    expect(t.effects, isEmpty);
  });

  test('effacer oublie ce qui était gardé, là où il l\'était', () {
    const at = (sketchId: Id<StoredSketch>('p'), edgeId: Id<StoredEdge>('e'));
    final kept = _after(SketchEditorState.idle, [
      const .start(_anchor),
      const .targetedAt(at),
    ]);
    final t = sketchTransition(kept, const .clear(), read)!;
    expect(t.next.draft, isNull);
    expect((t.effects.single as ForgetDraft).at, at);
  });

  test('une ligne sans point est refusée', () {
    expect(
      sketchTransition(
        SketchEditorState.idle,
        .drawLine(from: _w(0, 0), joints: const []),
        read,
      ),
      isNull,
    );
  });

  test('une ligne s\'écrit en latitudes, dans la mobilité du crayon', () {
    final bike = _after(SketchEditorState.idle, [
      const .chooseMobility(MobilityType.bike),
    ]);
    final t = sketchTransition(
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
    final drawn = _after(SketchEditorState.idle, [
      const .start(_anchor),
      .extend(_w(1, 0)),
      .extend(_w(2, 0)),
      const .release(),
    ]);
    final t = sketchTransition(
      drawn,
      const .chooseMobility(MobilityType.train),
      read,
    )!;
    expect(t.next, same(drawn));
    final later = t.effects.single as AfterWrites;
    expect((later.action as SketchReopenIn).type, MobilityType.train);
  });

  group('calques', () {
    final sketches = _Reading([
      _line('a', 0, 1),
      _line('b', 1, 2),
      _line('far', 5, 6),
    ]);

    test('des calques bout à bout se fondent', () {
      final t = sketchTransition(
        SketchEditorState.idle,
        const .mergeAll([Id('a'), Id('b')]),
        sketches,
      )!;
      expect((t.effects.single as RecordWrite).write, isA<WriteMergeAll>());
    });

    test('un calque qui ne touche pas les autres est refusé', () {
      expect(
        sketchTransition(
          SketchEditorState.idle,
          const .mergeAll([Id('a'), Id('far')]),
          sketches,
        ),
        isNull,
      );
      expect(
        sketchTransition(
          SketchEditorState.idle,
          const .mergeInto(Id('far'), Id('a')),
          sketches,
        ),
        isNull,
      );
    });

    test('supprimer le calque du tracé en cours oublie le tracé', () {
      const at = (sketchId: Id<StoredSketch>('a'), edgeId: Id<StoredEdge>('e'));
      final kept = _after(SketchEditorState.idle, [
        const .start(_anchor),
        const .targetedAt(at),
      ]);
      final t = sketchTransition(kept, .dropSketch(const Id('a')), sketches)!;
      expect(t.next.draft, isNull);
      final write = (t.effects.single as RecordWrite).write as WriteRemoval;
      expect(write.sketchIds, [const Id<StoredSketch>('a')]);
    });

    test('rien à supprimer est refusé', () {
      expect(
        sketchTransition(
          SketchEditorState.idle,
          const .dropSketches([]),
          sketches,
        ),
        isNull,
      );
    });
  });

  group('gomme', () {
    test('lever la gomme sans coup de gomme est refusé', () {
      expect(
        sketchTransition(SketchEditorState.idle, const .endRub(), read),
        isNull,
      );
      expect(
        sketchTransition(SketchEditorState.idle, const .cancelRub(), read),
        isNull,
      );
    });

    test('un coup de gomme qui efface va sur le disque au lever', () {
      final sketches = _Reading([
        StoredSketch.singleEdge(
          id: const Id('a'),
          startPoint: const LatLng(0, 0),
          points: const [LatLng(0, 1), LatLng(0, 2)],
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.bike)],
          updatedAt: DateTime(2026, 12, 20),
        ),
      ]);
      final rubbing = _after(SketchEditorState.idle, [
        .rubThrough([_w(1, 0)], radius: 0.1),
      ], sketches);
      expect(rubbing.rub!.changed, isTrue);

      final t = sketchTransition(rubbing, const .endRub(), sketches)!;
      expect(t.next.rub!.last, isNull);
      expect(t.effects.single, isA<CommitRub>());
    });
  });
}
