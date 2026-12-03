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

      await editor.dropPlan(id);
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
      expect(at!.vertex, 1);
      expect(at.point.value, const Offset(1, 0));
    });
  });
}
