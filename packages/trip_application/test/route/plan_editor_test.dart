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

  final movedPins = <(PinId, LatLng)>[];
  @override
  Future<void> movePin(PinId pin, LatLng to) async => movedPins.add((pin, to));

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
    late StoredSketch host;

    /// Un tracé gardé, puis une branche partie de son premier sommet : un
    /// calque neuf, qui tient à lui.
    Future<(StoredSketch, Id<StoredEdge>)> branched() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      host = repo.plans.single;

      editor.start(
        PlanSketchAnchor(
          planId: host.id,
          spot: PlanVertexSpot(edgeId: host.edges.single.id, vertex: 1),
          point: _w(1, 0),
        ),
      );
      _stroke(editor, [_w(1, 1), _w(1, 2)]);
      await editor.writes;
      final at = editor.state.target!;
      return (repo.plans.firstWhere((p) => p.id == at.planId), at.edgeId);
    }

    test("s'écrit dans un calque neuf, qui tient à son hôte", () async {
      final (plan, branch) = await branched();
      expect(repo.plans, hasLength(2));
      expect(plan.id, isNot(host.id));
      // L'hôte n'est pas coupé : plus de fourche.
      expect(
        repo.plans.firstWhere((p) => p.id == host.id).edges,
        hasLength(1),
      );
      final edge = plan.edges.single;
      expect(edge.id, branch);
      expect(plan.node(edge.from).on, host.id);
      expect(plan.node(edge.from).point, const LatLng(0, 1));
    });

    test('se reprend par son départ, sur son hôte', () async {
      final (plan, branch) = await branched();

      final draft = await editor.loadSketch(plan.id, branch);
      expect(draft, isNotNull);
      // Son ancre désigne un plan, pas la route : elle ne s'ajoute pas au
      // voyage tant que son hôte n'en est pas.
      expect(draft!.startAnchor, isA<PlanSketchAnchor>());
      // Le crayon repart de là où elle tient.
      expect(draft.startAnchor.point.value, const Offset(1, 0));
    });

    test('reprise, elle réécrit son arête sans en ajouter', () async {
      final (plan, branch) = await branched();
      final draft = await editor.loadSketch(plan.id, branch);

      editor.adopt(draft!);
      _stroke(editor, [_w(1, 3)]);
      await editor.writes;

      expect(repo.plans, hasLength(2));
      expect(
        repo.plans.firstWhere((p) => p.id == plan.id).edges,
        hasLength(1),
      );
      expect(editor.state.target!.edgeId, branch);
    });

    test("l'effacer laisse son hôte tel quel", () async {
      await branched();

      editor.clear();
      await editor.writes;

      expect(repo.plans, hasLength(1));
      expect(repo.plans.single.id, host.id);
      expect(repo.plans.single.edges, hasLength(1));
    });
  });

  group('repasser sur un tracé gardé', () {
    /// Un tracé gardé de quatre sommets : l'ancre, puis trois points.
    Future<StoredSketch> kept() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      return repo.plans.single;
    }

    /// Les longitudes de l'intérieur de l'arête : lisible, et c'est là que le
    /// redessin opère.
    List<double> interior() => [
      for (final p in repo.plans.single.edges.single.points) p.longitude,
    ];

    /// Part de l'arête au sommet [from], dessine [points], se lève sur elle
    /// en [to].
    void redraw(
      StoredSketch plan,
      double from,
      List<WorldOffset> points,
      double to,
    ) {
      final edge = plan.edges.single.id;
      editor.startOnPlan(planId: plan.id, edgeId: edge, position: from);
      for (final p in points) {
        editor.extend(p);
      }
      editor.releaseOn(edge, to);
    }

    test("rester sur l'arête la redessine entre le départ et l'arrivée", () async {
      final plan = await kept();
      final edge = plan.edges.single.id;
      editor.startOnPlan(planId: plan.id, edgeId: edge, position: 1);
      editor.alongPlan(_w(1.5, 0.1), position: 1.5);
      editor.alongPlan(_w(2.5, 0.1), position: 2.5);
      editor.releaseOn(edge, 3);
      await editor.writes;

      expect(repo.plans.single.edges, hasLength(1));
      expect(interior(), [1, 1.5, 2.5]);
    });

    test("la branche part d'où le doigt a quitté l'arête", () async {
      final plan = await kept();
      final edge = plan.edges.single.id;
      editor.startOnPlan(planId: plan.id, edgeId: edge, position: 1);
      // Le doigt suit l'arête jusqu'au sommet 2, puis la quitte.
      editor.alongPlan(_w(2, 0.1), position: 2);
      editor.offPlan(_w(2, 3));
      editor.offPlan(_w(2, 6));
      editor.release();
      await editor.writes;

      // Un calque neuf, qui part du sommet 2 où le doigt a quitté l'arête :
      // ce que le doigt a suivi n'y est pas.
      expect(repo.plans, hasLength(2));
      final layer = repo.plans.firstWhere((p) => p.id != plan.id);
      final branch = layer.edges.single;
      expect(layer.node(branch.from).point, const LatLng(0, 2));
      expect([for (final p in branch.points) p.latitude], [3]);
    });

    test("rester sur l'arête et se lever au départ ne fait rien", () async {
      final plan = await kept();
      final edge = plan.edges.single.id;
      editor.startOnPlan(planId: plan.id, edgeId: edge, position: 1);
      editor.alongPlan(_w(1.1, 0.1), position: 1.1);
      editor.releaseOn(edge, 1.2);
      await editor.writes;

      expect(interior(), [1, 2]);
      expect(editor.state.draft, isNull);
    });

    test('un bout de branche se prolonge sans fourcher', () async {
      final plan = await kept();
      editor.continuePlan(planId: plan.id, edgeId: plan.edges.single.id);
      _stroke(editor, [_w(4, 0)]);
      await editor.writes;

      expect(repo.plans, hasLength(1));
      expect(repo.plans.single.edges, hasLength(1));
      expect(interior(), [1, 2, 3]);
    });

    test("revenir sur l'arête remplace ce qui est entre les deux", () async {
      final plan = await kept();
      expect(interior(), [1, 2]);

      redraw(plan, 1, [_w(1.5, 5)], 3);
      await editor.writes;

      // Le sommet 2 a laissé la place au trait neuf ; le reste est intact,
      // et rien n'a fourché.
      expect(repo.plans, hasLength(1));
      expect(interior(), [1, 1.5]);
      expect(editor.state.draft, isNull);
    });

    test("à rebours, le trait est retourné dans le sens de l'arête", () async {
      final plan = await kept();

      redraw(plan, 3, [_w(2.5, 5), _w(1.5, 5)], 1);
      await editor.writes;

      expect(interior(), [1, 1.5, 2.5]);
    });

    test('se lever ailleurs fait un calque neuf', () async {
      final plan = await kept();
      final edge = plan.edges.single.id;
      editor.startOnPlan(planId: plan.id, edgeId: edge, position: 2);
      _stroke(editor, [_w(2, 3), _w(2, 6)]);
      await editor.writes;

      // L'hôte n'est pas coupé ; le calque tient à lui.
      expect(repo.plans, hasLength(2));
      expect(
        repo.plans.firstWhere((p) => p.id == plan.id).edges,
        hasLength(1),
      );
    });

    test("sur un plan fourchu d'avant les calques, revenir sur une autre "
        'arête remplace aussi, fourche comprise', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0), _w(5, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      final host = repo.plans.single;
      // Une fourche au sommet 3, comme on en gardait avant les calques.
      await repo.save(
        _trip,
        host
            .forkedAt(
              host.edges.single,
              3,
              points: const [LatLng(0, 3), LatLng(3, 3), LatLng(6, 3)],
              sources: const [StoredSpan(0, GeometrySource.drawn)],
              mobilities: const [StoredSpan(0, MobilityType.walk)],
            )
            .plan,
      );

      final plan = repo.plans.single;
      final first = plan.edges.firstWhere((e) => e.id == host.edges.single.id);
      final second = plan.edges.firstWhere(
        (e) => e.from == first.to && e.points.every((p) => p.latitude == 0),
      );

      // De x = 1 sur la première moitié à x = 5 sur la seconde, par en
      // dessous.
      editor.startOnPlan(planId: plan.id, edgeId: first.id, position: 1);
      editor.offPlan(_w(2, -1));
      editor.offPlan(_w(3, -1));
      editor.offPlan(_w(4, -1));
      editor.releaseOn(second.id, 2, planId: plan.id);
      await editor.writes;

      final after = repo.plans.single;
      final all = [
        for (final e in after.edges) ...e.points,
        for (final n in after.nodes)
          if (n.point case final p?) p,
      ];
      // L'ancien tracé entre x = 1 et x = 5 n'y est plus.
      expect(all, isNot(contains(const LatLng(0, 2))));
      expect(all, isNot(contains(const LatLng(0, 3))));
      expect(all, isNot(contains(const LatLng(0, 4))));
      // La fourche a glissé sur le trait, et sa branche avec elle.
      expect(all, contains(const LatLng(-1, 3)));
      expect(all, contains(const LatLng(6, 3)));
      expect(after.edges, hasLength(3));
    });

    test("d'une moitié à l'autre d'une fourche, le trait remplace "
        "l'original et garde la suite", () async {
      final plan = StoredSketch.singleEdge(
        id: Id<StoredSketch>('p'),
        points: const [LatLng(0, 1), LatLng(0, 2), LatLng(0, 3), LatLng(0, 4)],
        sources: const [StoredSpan(0, GeometrySource.drawn)],
        mobilities: const [StoredSpan(0, MobilityType.walk)],
        start: const EndRouteAnchor(),
        startPoint: const LatLng(0, 0),
        updatedAt: DateTime(2026),
      );
      // Une fourche en x = 2 coupe l'arête : on en part, et on revient sur
      // l'autre moitié, en x = 3, par un détour.
      final forked = plan.forkedAt(
        plan.edges.single,
        2,
        points: const [LatLng(0, 2), LatLng(5, 2)],
        sources: const [StoredSpan(0, GeometrySource.drawn)],
        mobilities: const [StoredSpan(0, MobilityType.walk)],
      ).plan;
      final first = forked.edges.first;
      final second = forked.edges.firstWhere((e) => e.from == first.to &&
          e.points.every((p) => p.latitude == 0));
      final detoured = forked.withDetour(
        from: first,
        fromVertex: 1,
        to: second.id,
        toVertex: 1,
        points: const [LatLng(-1, 1.5), LatLng(-1, 2.5)],
        mobility: MobilityType.walk,
      );
      // Le détour a remplacé l'original, la fourche a glissé dessus.
      final all = [
        for (final e in detoured.edges) ...e.points,
        for (final n in detoured.nodes)
          if (n.point case final p?) p,
      ];
      expect(all, isNot(contains(const LatLng(0, 2))));
      expect(all, containsAll(const [LatLng(0, 4), LatLng(-1, 1.5)]));
      expect(all, contains(const LatLng(5, 2)));
    });

    test("un redessin s'annule d'un seul geste", () async {
      final plan = await kept();
      redraw(plan, 1, [_w(1.5, 5)], 3);
      await editor.writes;

      editor.undo();
      await editor.writes;
      expect(interior(), [1, 2]);
    });
  });

  group('les plans gardés', () {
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

  group('recaler les coutures de la gomme', () {
    test('la gomme retient le segment droit qu\'elle a tiré', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.forgetInMemory();

      editor.rubThrough([_w(2, 0)], radius: 0.1);
      editor.endRub();
      await editor.writes;

      final seam = editor.state.seams.single;
      expect(seam.from, const LatLng(0, 1));
      expect(seam.to, const LatLng(0, 3));
    });

    test('la baguette remplace la couture, et s\'annule', () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      editor.rubThrough([_w(2, 0)], radius: 0.1);
      editor.endRub();
      await editor.writes;

      final seam = editor.state.seams.single;
      editor.snapSeams([
        (seam, const [LatLng(1, 2)]),
      ]);
      await editor.writes;
      expect(editor.state.seams, isEmpty);
      final edge = repo.plans.single.edges.single;
      expect(edge.points, [const LatLng(0, 1), const LatLng(1, 2)]);
      expect(repo.plans.single.node(edge.to).point, const LatLng(0, 3));

      editor.undo();
      await editor.writes;
      expect(repo.plans.single.edges.single.points, [const LatLng(0, 1)]);
    });
  });

  group('lignes', () {
    Future<StoredSketch> kept() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      return repo.plans.single;
    }

    test('une ligne libre est un calque neuf qui tient au sketch', () async {
      final host = await kept();
      editor.drawLine(
        planId: host.id,
        from: _w(1.5, 0),
        joints: [_w(1.5, 2), _w(3, 3)],
      );
      await editor.writes;

      expect(repo.plans, hasLength(2));
      // Le sketch d'origine n'a pas bougé.
      expect(repo.plans.firstWhere((p) => p.id == host.id).edges.single.points,
          host.edges.single.points);
      final line = repo.plans.firstWhere((p) => p.id != host.id);
      final edge = line.edges.single;
      final start = line.node(edge.from);
      expect(start.on, host.id);
      expect(start.point, const LatLng(0, 1.5));
      expect(edge.points, [const LatLng(2, 1.5)]);
      expect(line.node(edge.to).point, const LatLng(3, 3));
      expect(line.node(edge.to).on, isNull);

      editor.undo();
      await editor.writes;
      expect(repo.plans, hasLength(1));
    });

    test("une ligne qui s'arrête sur un sketch y tient aussi", () async {
      final host = await kept();
      editor.drawLine(
        planId: host.id,
        from: _w(1, 0),
        joints: [_w(2, 2)],
        end: (planId: host.id, point: _w(3.5, 0)),
      );
      await editor.writes;

      final line = repo.plans.firstWhere((p) => p.id != host.id);
      final edge = line.edges.single;
      expect(edge.points, [const LatLng(2, 2)]);
      expect(line.node(edge.to).point, const LatLng(0, 3.5));
      expect(line.node(edge.to).on, host.id);
    });
  });

  group('calques', () {
    Future<StoredSketch> kept() async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      return repo.plans.single;
    }

    test('un calque qui tient à son hôte par ses deux bouts s\'y fond',
        () async {
      final host = await kept();
      editor.drawLine(
        planId: host.id,
        from: _w(1.5, 0),
        joints: [_w(2, 2), _w(3, 2)],
        end: (planId: host.id, point: _w(3, 0)),
      );
      await editor.writes;
      final layer = repo.plans.firstWhere((p) => p.id != host.id);
      expect(layer.mergesInto, host.id);

      editor.mergeLayer(layer.id);
      await editor.writes;

      expect(repo.plans, hasLength(1));
      final points = repo.plans.single.edges.single.points;
      // De 1.5 à 3, la ligne remplace l'original : le sommet 2 est parti.
      expect(points, [
        const LatLng(0, 1),
        const LatLng(0, 1.5),
        const LatLng(2, 2),
        const LatLng(2, 3),
        const LatLng(0, 3),
      ]);

      editor.undo();
      await editor.writes;
      expect(repo.plans, hasLength(2));
    });

    test('à rebours, le calque est retourné dans le sens de son hôte',
        () async {
      final host = await kept();
      editor.drawLine(
        planId: host.id,
        from: _w(3, 0),
        joints: [_w(2, 2)],
        end: (planId: host.id, point: _w(1.5, 0)),
      );
      await editor.writes;
      final layer = repo.plans.firstWhere((p) => p.id != host.id);

      editor.mergeLayer(layer.id);
      await editor.writes;
      expect(repo.plans.single.edges.single.points, [
        const LatLng(0, 1),
        const LatLng(0, 1.5),
        const LatLng(2, 2),
        const LatLng(0, 3),
      ]);
    });

    test('supprimer un calque le retire en entier, et s\'annule', () async {
      final host = await kept();
      editor.dropPlan(host.id);
      await editor.writes;
      expect(repo.plans, isEmpty);

      editor.undo();
      await editor.writes;
      expect(repo.plans, hasLength(1));
    });
  });

  group('pins et arêtes désignées', () {
    test("un pin déplacé s'annule et se rétablit", () async {
      final pin = PinId('p');
      editor.recordPinMove(
        pin,
        from: const LatLng(0, 0),
        to: const LatLng(1, 1),
      );
      await editor.writes;
      expect(editor.state.history.canUndo, isTrue);

      editor.undo();
      await editor.writes;
      expect(editor.movedPins.last, (pin, const LatLng(0, 0)));

      editor.redo();
      await editor.writes;
      expect(editor.movedPins.last, (pin, const LatLng(1, 1)));
    });

    test("supprimer une arête s'annule", () async {
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      editor.forgetInMemory();
      final plan = repo.plans.single;

      editor.dropEdge(plan.id, plan.edges.single.id);
      await editor.writes;
      expect(repo.plans, isEmpty);

      editor.undo();
      await editor.writes;
      expect(repo.plans, hasLength(1));
    });
  });

  group('une mobilité par calque', () {
    test('changer de mobilité en cours de tracé ouvre un calque neuf au bout',
        () async {
      editor.chooseMobility(MobilityType.bike);
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final first = repo.plans.single;

      editor.chooseMobility(MobilityType.train);
      await editor.writes;
      _stroke(editor, [_w(3, 0), _w(4, 0)]);
      await editor.writes;

      expect(repo.plans, hasLength(2));
      final host = repo.plans.firstWhere((p) => p.id == first.id);
      expect(host.edges.single.mobilities.map((s) => s.value),
          [MobilityType.bike]);
      final next = repo.plans.firstWhere((p) => p.id != first.id);
      final edge = next.edges.single;
      expect(next.node(edge.from).on, first.id);
      expect(next.node(edge.from).point, const LatLng(0, 2));
      expect(edge.mobilities.map((s) => s.value), [MobilityType.train]);
    });

    test('choisir la même mobilité ne coupe rien', () async {
      editor.chooseMobility(MobilityType.bike);
      editor.start(_anchor);
      _stroke(editor, [_w(1, 0)]);
      await editor.writes;
      editor.chooseMobility(MobilityType.bike);
      _stroke(editor, [_w(2, 0)]);
      await editor.writes;
      expect(repo.plans, hasLength(1));
    });
  });
}
