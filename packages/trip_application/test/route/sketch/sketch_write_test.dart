import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

Id<StoredSketch> _p(String id) => Id<StoredSketch>(id);
Id<StoredEdge> _e(String id) => Id<StoredEdge>(id);
const _origin = LatLng(43.2, 5.3);

/// Ce que la session a dessiné : trois points après l'ancre.
List<LatLng> _drawn() => [
  const LatLng(43.21, 5.31),
  const LatLng(43.22, 5.32),
  const LatLng(43.23, 5.33),
];

SketchWrite _write({
  SketchOrigin? origin,
  SketchTarget? target,
  List<LatLng>? points,
  List<StoredSpan<MobilityType>>? mobilities,
}) => SketchWrite(
  origin: origin ?? const PointOrigin(point: _origin),
  points: points ?? _drawn(),
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: mobilities ?? const [StoredSpan(0, MobilityType.bike)],
  target: target,
);

/// Un calque déjà gardé.
StoredSketch _kept() => writeSketch(
  plans: const [],
  write: _write(),
  newPlanId: _p('plan-1'),
).plan;

void main() {
  group('writeSketch', () {
    test('sans cible : un calque neuf d\'une arête', () {
      final out = writeSketch(
        plans: const [],
        write: _write(),
        newPlanId: _p('plan-1'),
      );

      expect(out.plan.id, _p('plan-1'));
      expect(out.plan.edges.length, 1);
      expect(out.at.planId, _p('plan-1'));
      expect(out.at.edgeId, out.plan.edges.single.id);
      // L'ancre ouvre la polyligne sans faire partie des points dessinés.
      expect(out.plan.line, equals([_origin, ..._drawn()]));
    });

    test('avec une cible : la même arête est réécrite', () {
      final kept = _kept();
      final at = (planId: kept.id, edgeId: kept.edges.single.id);
      final longer = [..._drawn(), const LatLng(43.24, 5.34)];

      final out = writeSketch(
        plans: [kept],
        write: _write(target: at, points: longer),
        newPlanId: _p('jamais-utilisé'),
      );

      expect(out.plan.id, kept.id);
      expect(out.at, at);
      expect(out.plan.edges.length, 1);
      expect(out.plan.edges.single.pointCount, longer.length + 1);
    });

    test('une cible disparue ne perd pas le tracé : un plan neuf', () {
      final out = writeSketch(
        plans: const [],
        write: _write(target: (planId: _p('effacé'), edgeId: _e('effacé-e'))),
        newPlanId: _p('plan-2'),
      );
      expect(out.plan.id, _p('plan-2'));
      expect(out.at.planId, _p('plan-2'));
    });

    test("depuis un tracé : un calque neuf, et l'hôte ne change pas", () {
      final kept = _kept();

      final out = writeSketch(
        plans: [kept],
        write: _write(origin: PointOrigin(point: _drawn()[1])),
        newPlanId: _p('calque'),
      );

      expect(out.plan.id, _p('calque'));
      expect(out.at.planId, _p('calque'));
      expect(out.at.edgeId, out.plan.edges.single.id);
      expect(out.plan.line.first, _drawn()[1]);
    });

    test('le calque réécrit ensuite n\'en ajoute pas un deuxième', () {
      final kept = _kept();
      final first = writeSketch(
        plans: [kept],
        write: _write(origin: PointOrigin(point: _drawn()[1])),
        newPlanId: _p('x'),
      );

      // Le geste suivant : même session, donc la cible est connue.
      final second = writeSketch(
        plans: [first.plan],
        write: _write(
          origin: PointOrigin(point: _drawn()[1]),
          target: first.at,
          points: [..._drawn(), const LatLng(43.9, 5.9)],
        ),
        newPlanId: _p('x'),
      );

      expect(second.plan.edges.length, first.plan.edges.length);
      expect(second.at, first.at);
    });

    test('les portions passent du repère du tampon à celui de l\'arête', () {
      // Deux portions : dessiné depuis le premier point, recalé depuis le
      // troisième. Dans l'arête, tout glisse d'un cran sauf la première, qui
      // couvre aussi le segment parti du départ.
      final write = SketchWrite(
        origin: const PointOrigin(point: _origin),
        points: _drawn(),
        sources: const [
          StoredSpan(0, GeometrySource.drawn),
          StoredSpan(2, GeometrySource.matched),
        ],
        mobilities: const [StoredSpan(0, MobilityType.bike)],
      );
      expect(
        write.edgeSources,
        equals(const [
          StoredSpan(0, GeometrySource.drawn),
          StoredSpan(3, GeometrySource.matched),
        ]),
      );

      final out = writeSketch(
        plans: const [],
        write: write,
        newPlanId: _p('plan-4'),
      );
      expect(out.plan.edges.single.sources, equals(write.edgeSources));
    });
  });
}
