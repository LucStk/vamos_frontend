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
  RouteAnchor? end,
  List<StoredSpan<MobilityType>>? mobilities,
}) => SketchWrite(
  origin: origin ?? const RouteOrigin(EndRouteAnchor(), point: _origin),
  points: points ?? _drawn(),
  sources: const [StoredSpan(0, GeometrySource.drawn)],
  mobilities: mobilities ?? const [StoredSpan(0, MobilityType.bike)],
  end: end,
  target: target,
);

/// Un plan déjà gardé, d'une seule arête partie de l'arrivée.
StoredSketch _kept() => writeSketch(
  plans: const [],
  write: _write(),
  newPlanId: _p('plan-1'),
).plan;

void main() {
  group('writeSketch', () {
    test('sans cible et depuis la route : un plan neuf d\'une arête', () {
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
      expect(
        out.plan.lineOf(out.plan.edges.single, onRoute: (_) => _origin),
        equals([_origin, ..._drawn()]),
      );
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

    test('depuis un tracé : un calque neuf qui y tient, et la cible le '
        'désigne', () {
      final kept = _kept();
      final host = kept.edges.single;

      final out = writeSketch(
        plans: [kept],
        write: _write(
          origin: ForkOrigin(
            planId: kept.id,
            edgeId: host.id,
            vertex: 2,
            point: _drawn()[1],
          ),
        ),
        newPlanId: _p('calque'),
      );

      // Un plan à lui : l'hôte n'est pas coupé.
      expect(out.plan.id, _p('calque'));
      expect(out.at.planId, _p('calque'));
      expect(out.at.edgeId, out.plan.edges.single.id);
      final start = out.plan.node(out.plan.edges.single.from);
      expect(start.on, kept.id);
      expect(start.point, _drawn()[1]);
    });

    test('la branche réécrite ensuite n\'en ajoute pas une deuxième', () {
      final kept = _kept();
      final host = kept.edges.single;
      final first = writeSketch(
        plans: [kept],
        write: _write(
          origin: ForkOrigin(
            planId: kept.id,
            edgeId: host.id,
            vertex: 2,
            point: _drawn()[1],
          ),
        ),
        newPlanId: _p('x'),
      );

      // Le geste suivant : même session, donc la cible est connue.
      final second = writeSketch(
        plans: [first.plan],
        write: _write(
          origin: ForkOrigin(
            planId: kept.id,
            edgeId: host.id,
            vertex: 2,
            point: _drawn()[1],
          ),
          target: first.at,
          points: [..._drawn(), const LatLng(43.9, 5.9)],
        ),
        newPlanId: _p('x'),
      );

      expect(second.plan.edges.length, first.plan.edges.length);
      expect(second.at, first.at);
    });

    test('un calque tient à son hôte même absent : le lien ne se suit pas',
        () {
      final out = writeSketch(
        plans: const [],
        write: _write(
          origin: ForkOrigin(
            planId: _p('absent'),
            edgeId: _e('absent-e'),
            vertex: 1,
            point: _origin,
          ),
        ),
        newPlanId: _p('plan-3'),
      );
      expect(out.plan.node(out.plan.edges.single.from).on, _p('absent'));
      // Le lien survit à l'écriture.
      final read = StoredSketch.fromJson(out.plan.toJson());
      expect(read.node(read.edges.single.from).on, _p('absent'));
    });

    test('les portions passent du repère du tampon à celui de l\'arête', () {
      // Deux portions : vélo depuis le premier point dessiné, train depuis le
      // troisième. Dans l'arête, tout glisse d'un cran sauf la première, qui
      // couvre aussi le segment parti de l'ancre.
      final write = _write(
        mobilities: const [
          StoredSpan(0, MobilityType.bike),
          StoredSpan(2, MobilityType.train),
        ],
      );
      expect(
        write.edgeMobilities,
        equals(const [
          StoredSpan(0, MobilityType.bike),
          StoredSpan(3, MobilityType.train),
        ]),
      );

      final out = writeSketch(
        plans: const [],
        write: write,
        newPlanId: _p('plan-4'),
      );
      expect(out.plan.edges.single.mobilities, equals(write.edgeMobilities));
    });
  });
}
