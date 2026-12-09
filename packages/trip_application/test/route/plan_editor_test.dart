import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';

final _trip = TripId('t');

/// Les plans gardés, en mémoire : ce que l'appareil ferait, sans l'appareil.
final class _Repo implements StoredSketchesRepository {
  final List<StoredSketch> plans = [];

  @override
  Future<List<StoredSketch>> load(TripId tripId) async => List.of(plans);

  @override
  Future<void> save(TripId tripId, StoredSketch plan) async {
    plans
      ..removeWhere((p) => p.id == plan.id)
      ..insert(0, plan);
  }

  @override
  Future<void> remove(TripId tripId, Id<StoredSketch> planId) async =>
      plans.removeWhere((p) => p.id == planId);

  @override
  void forget(TripId tripId) {}
}

/// Un plan cartésien : la longitude est x, la latitude y. Les tests n'ont pas
/// besoin de Mercator, seulement d'un aller-retour fidèle.
final class _Projector implements SketchProjector {
  @override
  LatLng toLatLng(WorldOffset point) =>
      LatLng(point.value.dy, point.value.dx);

  @override
  WorldOffset toWorld(LatLng point) =>
      WorldOffset(Offset(point.longitude, point.latitude));

  @override
  RouteAnchor? toRouteAnchor(SketchAnchor anchor) => switch (anchor) {
    RouteSketchAnchor(spot: RouteStartSpot()) => const StartRouteAnchor(),
    RouteSketchAnchor() => const EndRouteAnchor(),
    // Une branche part d'un tracé : rien à donner au serveur.
    PlanSketchAnchor() => null,
  };
}

final class _Editor with PlanEditor {
  _Editor(this.plansRepo);

  @override
  PlanStore state = PlanStore.idle;

  @override
  TripId get tripId => _trip;

  @override
  final StoredSketchesRepository plansRepo;

  @override
  final SketchProjector projector = _Projector();

  @override
  List<StoredSketch> get keptPlans => (plansRepo as _Repo).plans;

  /// `RouteFields` est scellée : on prend le modèle concret du paquet.
  @override
  RouteFields? get route => RouteRemoteModel(
    id: _trip,
    geometry: const [LatLng(0, 0), LatLng(0, 1)],
    startPoint: const LatLng(0, 0),
  );

  int changes = 0;
  @override
  void plansChanged() => changes++;

  final failures = <String>[];
  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      failures.add(what);
}

const _anchor = RouteSketchAnchor(
  spot: RouteEndSpot(),
  point: WorldOffset(Offset.zero),
);

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Un trait complet : le crayon se pose, bouge, se lève.
void _stroke(_Editor editor, List<WorldOffset> points) {
  for (final p in points) {
    editor.extend(p);
  }
  editor.release();
}

void main() {
  late _Repo repo;
  late _Editor editor;

  setUp(() {
    repo = _Repo();
    editor = _Editor(repo);
  });

  group("garder le tracé", () {
    test('un geste levé écrit un plan', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      expect(repo.plans, hasLength(1));
      final edge = repo.plans.single.edges.single;
      // L'ancre ouvre la ligne sans compter parmi les points intérieurs.
      expect(edge.points, hasLength(1));
      expect(editor.failures, isEmpty);
    });

    test('le geste suivant réécrit la même arête', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0)]);
      await editor.writes;
      final first = repo.plans.single.id;

      _stroke(editor, [_w(2, 0)]);
      await editor.writes;

      // Un seul plan : le tracé a retenu son arête au premier enregistrement.
      expect(repo.plans, hasLength(1));
      expect(repo.plans.single.id, first);
      expect(editor.state.target, isNotNull);
    });

    test("tout effacer oublie le plan, mais pas la mobilité du crayon", () async {
      editor.chooseMobility(MobilityType.train);
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      expect(repo.plans, hasLength(1));

      editor.erase(5);
      await editor.writes;

      expect(repo.plans, isEmpty);
      expect(editor.state.mobility, MobilityType.train);
    });

    test('effacer le tracé oublie ce qui était gardé', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      editor.clear();
      await editor.writes;

      // Le bug qu'on a corrigé : la cible était perdue avant qu'on puisse
      // oublier le plan, qui restait sur l'appareil sans tracé.
      expect(repo.plans, isEmpty);
      expect(editor.state.draft, isNull);
    });

    test("quitter l'outil laisse le plan sur l'appareil", () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      editor.forgetInMemory();
      await editor.writes;

      expect(editor.state.draft, isNull);
      expect(repo.plans, hasLength(1));
    });
  });

  group('une branche', () {
    /// Un tracé gardé, puis une branche partie de son premier sommet.
    Future<(StoredSketch, Id<StoredEdge>)> branched() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final host = repo.plans.single;

      editor.start(
        PlanSketchAnchor(
          planId: host.id,
          spot: PlanVertexSpot(edgeId: host.edges.single.id, vertex: 1),
          point: _w(1, 0),
        ),
      );
      _stroke(editor, [_w(1, 1), _w(1, 2)]);
      await editor.writes;
      return (repo.plans.single, editor.state.target!.edgeId);
    }

    test("s'écrit dans le plan de son hôte, sans le remplacer", () async {
      final (plan, branch) = await branched();
      // Un seul plan : la branche a fourché l'arête hôte au lieu d'en faire
      // un autre.
      expect(repo.plans, hasLength(1));
      expect(plan.edges.any((e) => e.id == branch), isTrue);
      // L'hôte a été coupé au sommet de la fourche : deux moitiés, plus elle.
      expect(plan.edges, hasLength(3));
    });

    test('se reprend par le nœud où elle est accrochée', () async {
      final (plan, branch) = await branched();

      final draft = await editor.loadSketch(plan.id, branch);
      expect(draft, isNotNull);
      // Son ancre désigne le plan, pas la route : elle ne s'ajoute pas au
      // voyage tant que son hôte n'en est pas.
      expect(draft!.isBranch, isTrue);
      expect(draft.startAnchor, isA<PlanSketchAnchor>());
      expect(
        (draft.startAnchor as PlanSketchAnchor).spot,
        isA<PlanNodeSpot>(),
      );
      // Le crayon repart de la fourche.
      expect(draft.startAnchor.point.value, const Offset(1, 0));
    });

    test('reprise, elle réécrit son arête sans refourcher', () async {
      final (plan, branch) = await branched();
      final draft = await editor.loadSketch(plan.id, branch);

      editor.adopt(draft!);
      _stroke(editor, [_w(1, 3)]);
      await editor.writes;

      // Toujours trois arêtes : la branche a été réécrite, pas refourchée.
      expect(repo.plans.single.edges, hasLength(3));
      expect(editor.state.target!.edgeId, branch);
    });

    test("l'effacer laisse son hôte sur l'appareil", () async {
      final (_, branch) = await branched();

      editor.clear();
      await editor.writes;

      // Le bug : oublier une branche retirait tout le plan, donc le tracé
      // d'où elle partait.
      expect(repo.plans, hasLength(1));
      expect(repo.plans.single.edges.any((e) => e.id == branch), isFalse);
      expect(repo.plans.single.edges, hasLength(2));
    });
  });

  group('un redessin', () {
    /// Un tracé gardé de quatre sommets : l'ancre, puis trois points.
    Future<StoredSketch> kept() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      return repo.plans.single;
    }

    /// Les longitudes de l'intérieur de l'arête : lisible, et c'est là que le
    /// redessin opère.
    List<double> interior() => [
      for (final p in repo.plans.single.edges.single.points) p.longitude,
    ];

    test('ouvre un tracé posé sur la première borne', () async {
      final plan = await kept();
      editor.startRedraw(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1,
        to: 3,
      );

      expect(editor.state.redraw, isNotNull);
      expect(editor.state.redraw!.from, 1);
      expect(editor.state.redraw!.to, 3);
      // Le crayon est sur le sommet 1, et le tracé n'a pas de cible : ses
      // écritures passent par le redessin.
      expect(editor.state.draft!.startAnchor.point.value, const Offset(1, 0));
      expect(editor.state.target, isNull);
    });

    test('un geste recoud le trait neuf dans l\'arête', () async {
      final plan = await kept();
      expect(interior(), [1, 2]);

      editor.startRedraw(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1,
        to: 3,
      );
      _stroke(editor, [_w(1.5, 5)]);
      await editor.writes;

      // Le sommet 2 a laissé la place au trait neuf ; le reste est intact.
      expect(repo.plans, hasLength(1));
      expect(interior(), [1, 1.5]);
    });

    test('le geste suivant recoud dans l\'arête d\'avant, pas dans la sienne', () async {
      final plan = await kept();
      editor.startRedraw(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1,
        to: 3,
      );

      _stroke(editor, [_w(1.5, 5)]);
      await editor.writes;
      _stroke(editor, [_w(1.7, 5)]);
      await editor.writes;

      // Deux points neufs à la place d'un seul sommet : le second geste n'a
      // pas recousu dans le résultat du premier.
      expect(interior(), [1, 1.5, 1.7]);
    });

    test('effacer rend l\'arête telle qu\'elle était', () async {
      final plan = await kept();
      editor.startRedraw(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1,
        to: 3,
      );
      _stroke(editor, [_w(1.5, 5)]);
      await editor.writes;
      expect(interior(), [1, 1.5]);

      editor.clear();
      await editor.writes;

      expect(interior(), [1, 2]);
      expect(editor.state.redraw, isNull);
      expect(editor.state.draft, isNull);
    });
  });

  group('effacer une portion', () {
    test('recoud le début à la fin', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      final plan = repo.plans.single;

      await editor.erasePortion(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1,
        to: 3,
      );

      // Le sommet du milieu s'en va ; l'arête reste, et ses deux nœuds avec.
      final edge = repo.plans.single.edges.single;
      expect([for (final p in edge.points) p.longitude], [1]);
      expect(repo.plans, hasLength(1));
      expect(editor.failures, isEmpty);
    });

    test('une portion plus courte qu\'un segment ne fait rien', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      final plan = repo.plans.single;
      final before = plan.edges.single.points.length;

      // Les deux bornes tombent sur le même sommet.
      await editor.erasePortion(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        from: 1.1,
        to: 1.3,
      );

      expect(repo.plans.single.edges.single.points, hasLength(before));
    });
  });

  group('les plans gardés', () {
    test('se renomment et se suppriment', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final id = repo.plans.single.id;

      await editor.renamePlan(id, 'par la côte');
      expect(repo.plans.single.title, 'par la côte');

      // Un titre vide retire le nom plutôt que d'en poser un blanc.
      await editor.renamePlan(id, '');
      expect(repo.plans.single.title, isNull);

      await editor.dropEdge(id, repo.plans.single.edges.single.id);
      expect(repo.plans, isEmpty);
    });

    test("se reprennent tels qu'ils ont été dessinés", () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final plan = repo.plans.single;

      final draft = await editor.loadSketch(plan.id, plan.edges.single.id);
      expect(draft, isNotNull);
      expect([for (final p in draft!.points) p.value], [
        const Offset(1, 0),
        const Offset(2, 0),
      ]);
      expect(draft.target, (planId: plan.id, edgeId: plan.edges.single.id));
    });

    test('un sommet du tracé ancre une branche', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final plan = repo.plans.single;

      // La polyligne de l'arête : l'ancre, puis les deux points dessinés.
      final at = editor.planAnchorAt(
        planId: plan.id,
        edgeId: plan.edges.single.id,
        position: 1.4,
      );
      expect(at, isNotNull);
      // Au sommet le plus proche, et pas entre deux.
      expect(
        at!.spot,
        PlanVertexSpot(edgeId: plan.edges.single.id, vertex: 1),
      );
      expect(at.point.value, const Offset(1, 0));
    });
  });

  group('annuler et rétablir', () {
    /// Les points de l'unique arête gardée, nœuds compris, en (x, y).
    List<Offset> kept() {
      final plan = repo.plans.single;
      final edge = plan.edges.single;
      return [
        for (final p in [...edge.points, plan.node(edge.to).point!])
          Offset(p.longitude, p.latitude),
      ];
    }

    test('annuler un trait le défait, et le tracé repart de là', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      _stroke(editor, [_w(3, 0), _w(4, 0)]);
      await editor.writes;

      editor.undo();
      await editor.writes;
      expect(kept(), [const Offset(1, 0), const Offset(2, 0)]);
      expect([for (final p in editor.state.draft!.points) p.value], [
        const Offset(1, 0),
        const Offset(2, 0),
      ]);

      // Le trait suivant prolonge ce qui reste, dans la même arête.
      _stroke(editor, [_w(5, 0)]);
      await editor.writes;
      expect(repo.plans, hasLength(1));
      expect(kept(), [
        const Offset(1, 0),
        const Offset(2, 0),
        const Offset(5, 0),
      ]);
      // Le trait défait est perdu : rien à rétablir.
      expect(editor.state.history.canRedo, isFalse);
    });

    test('annuler le premier trait oublie le plan, rétablir le rend', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      editor.undo();
      await editor.writes;
      expect(repo.plans, isEmpty);
      // Le crayon revient à son ancre.
      expect(editor.state.draft!.points, isEmpty);

      editor.redo();
      await editor.writes;
      expect(kept(), [const Offset(1, 0), const Offset(2, 0)]);
      expect(editor.state.draft!.points, hasLength(2));
    });

    test('la gomme efface au lever du doigt, et s\'annule', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.forgetInMemory();

      editor.rubThrough([_w(2, 0)], radius: 0.1);
      // À l'écran seulement, tant que le doigt est posé.
      expect(kept(), hasLength(3));
      final shown = editor.state.rub!.shown.single.edges.single.points;
      expect(shown, [const LatLng(0, 1)]);

      editor.endRub();
      await editor.writes;
      expect(kept(), [const Offset(1, 0), const Offset(3, 0)]);

      editor.undo();
      await editor.writes;
      expect(kept(), hasLength(3));
      // La carte montre de nouveau le disque.
      expect(editor.state.rub, isNull);

      editor.redo();
      await editor.writes;
      expect(kept(), [const Offset(1, 0), const Offset(3, 0)]);
    });

    test('un coup de gomme qui ne touche rien ne fait pas de pas', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      editor.undo();
      await editor.writes;
      editor.redo();
      await editor.writes;
      expect(editor.state.history.canRedo, isFalse);

      editor.rubThrough([_w(9, 9)], radius: 0.1);
      editor.endRub();
      await editor.writes;

      editor.undo();
      await editor.writes;
      // C'est le trait qui s'est défait, pas un coup de gomme vide.
      expect(repo.plans, isEmpty);
    });

    test('effacer le tracé oublie l\'historique', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      expect(editor.state.history.canUndo, isTrue);

      editor.clear();
      await editor.writes;
      expect(editor.state.history.canUndo, isFalse);
    });
  });
}
