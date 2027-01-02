import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:test/test.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

final _trip = TripId('t');

/// Le serveur des calques : il garde tout, tout de suite.
final class _Server implements LayersRepository<TripId> {
  int reads = 0;

  final kept = <Id<StoredSketch>, StoredSketch>{};

  @override
  Future<Either<Failure, LayersRead>> fetch(TripId owner) async {
    reads++;
    return Right((
      sketches: [...kept.values],
      arrangement: (
        order: <String>[],
        hidden: <String>{},
        folders: <LayerFolder>[],
      ),
      compositions: <StoredComposition>[],
    ));
  }

  @override
  Future<Either<Failure, Unit>> saveSketch(
    TripId owner,
    StoredSketch sketch,
  ) async {
    kept[sketch.id] = sketch;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeSketch(
    TripId owner,
    Id<StoredSketch> sketchId,
  ) async {
    kept.remove(sketchId);
    return const Right(unit);
  }

  /// Le « routeur » passe par le milieu, un degré plus au nord.
  @override
  Future<Either<Failure, ComputedLayer>> compute(
    TripId owner, {
    required Id<StoredSketch> sketchId,
    required List<LatLng> points,
    required MobilityType mobility,
  }) async {
    final (a, b) = (points.first, points.last);
    final sketch = kept[sketchId] = StoredSketch.singleEdge(
      id: sketchId,
      startPoint: a,
      points: [
        LatLng(
          (a.latitude + b.latitude) / 2 + 1,
          (a.longitude + b.longitude) / 2,
        ),
        b,
      ],
      sources: const [StoredSpan(0, GeometrySource.computed)],
      mobilities: [StoredSpan(0, mobility)],
      updatedAt: DateTime.now(),
    );
    return Right((sketch: sketch, failure: null));
  }

  @override
  Future<Either<Failure, Unit>> arrange(
    TripId owner,
    LayerArrangement arrangement,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> saveComposition(
    TripId owner,
    StoredComposition composition,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> follow(
    TripId owner,
    Id<StoredComposition>? compositionId,
  ) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> removeComposition(
    TripId owner,
    Id<StoredComposition> compositionId,
  ) async => const Right(unit);
}

/// Les calques gardés, en mémoire : ce que l'application monte, sans elle.
final class _Repo
    with OptimisticRunner<LayersStore>, LayersStoreEditor<TripId> {
  @override
  final _Server layersRepo = _Server();

  @override
  TripId get owner => _trip;

  @override
  final mutationQueue = MutationQueue<Object>();

  @override
  LayersStore state = LayersStore.empty;

  List<StoredSketch> get sketches => state.sketches;

  /// Des tracés déjà gardés au serveur, et lus.
  void seed(List<StoredSketch> sketches) {
    for (final p in sketches) {
      layersRepo.kept[p.id] = p;
    }
    state = state.readFrom((
      sketches: [...this.sketches, ...sketches],
      arrangement: state.arrangement,
      compositions: state.compositions,
    ), since: state.writes);
  }
}

/// Un tracé cartésien : la longitude est x, la latitude y. Les tests n'ont pas
/// besoin de Mercator, seulement d'un aller-retour fidèle.
final class _Projector implements SketchProjector {
  @override
  LatLng toLatLng(WorldOffset point) => LatLng(point.value.dy, point.value.dx);

  @override
  WorldOffset toWorld(LatLng point) =>
      WorldOffset(Offset(point.longitude, point.latitude));
}

/// L'historique du voyage : il rejoue les tracés par l'éditeur, retient les
/// pins qu'il déplace.
final class _History with HistoryRunner<EditStep>, TripHistory {
  @override
  TripEditHistory state = const TripEditHistory.empty();

  late final _Editor editor;

  @override
  Future<void> replaySketch(SketchStep step, {required bool back}) =>
      editor.replaySketch(step, back: back);

  final movedPins = <(PinId, PinPlace)>[];
  @override
  Future<void> movePin(PinId pin, PinPlace to) async =>
      movedPins.add((pin, to));

  final restoredLayers = <LayerSnapshot>[];
  @override
  Future<void> restoreLayers(LayerSnapshot snapshot) async =>
      restoredLayers.add(snapshot);

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      editor.failures.add(what);

  @override
  Future<void> setWaypoint(WaypointFields waypoint) async {}

  @override
  Future<void> setPinText(PinId pin, PinText text) async {}
}

final class _Editor with SketchEditor<TripId> {
  _Editor(this.layers) {
    history.editor = this;
  }

  @override
  final _History history = _History();

  void undo() => history.undo();
  void redo() => history.redo();

  @override
  SketchEditorState state = SketchEditorState.idle;

  @override
  TripId get owner => _trip;

  @override
  final _Repo layers;

  @override
  final SketchProjector projector = _Projector();

  final failures = <String>[];
  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      failures.add(what);

  final strokes = <DrawnStroke>[];
  @override
  void strokeDrawn(DrawnStroke stroke) => strokes.add(stroke);
}

const _anchor = RouteSketchAnchor(
  spot: RouteEndSpot(),
  point: WorldOffset(Offset.zero),
);

WorldOffset _w(double x, double y) => WorldOffset(Offset(x, y));

/// Un trait complet : le crayon se pose, bouge, se lève.
void _stroke(_Editor editor, List<WorldOffset> points) {
  for (final p in points) {
    editor.dispatch(.extend(p));
  }
  editor.dispatch(.release());
}

void main() {
  late _Repo repo;
  late _Editor editor;

  setUp(() {
    repo = _Repo();
    editor = _Editor(repo);
  });

  group("garder le tracé", () {
    test('un geste levé écrit un tracé', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      expect(repo.sketches, hasLength(1));
      final edge = repo.sketches.single.edges.single;
      // L'ancre ouvre la ligne sans compter parmi les points intérieurs.
      expect(edge.points, hasLength(1));
      expect(editor.failures, isEmpty);
    });

    test('le geste suivant réécrit la même arête', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0)]);
      await editor.writes;
      final first = repo.sketches.single.id;

      _stroke(editor, [_w(2, 0)]);
      await editor.writes;

      // Un seul tracé : le tracé a retenu son arête au premier enregistrement.
      expect(repo.sketches, hasLength(1));
      expect(repo.sketches.single.id, first);
      expect(editor.state.target, isNotNull);
    });

    test(
      "tout effacer oublie le tracé, mais pas la mobilité du crayon",
      () async {
        editor.dispatch(.chooseMobility(MobilityType.train));
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0)]);
        await editor.writes;
        expect(repo.sketches, hasLength(1));

        editor.dispatch(.erase(5));
        await editor.writes;

        expect(repo.sketches, isEmpty);
        expect(editor.state.mobility, MobilityType.train);
      },
    );

    test("effacer avant que le trait soit gardé l'oublie aussi", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      // Pas d'attente : l'écriture du trait est encore en route.
      editor.dispatch(.clear());
      await editor.writes;

      expect(repo.sketches, isEmpty);
    });

    test('effacer le tracé oublie ce qui était gardé', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      editor.dispatch(.clear());
      await editor.writes;

      // Le bug qu'on a corrigé : la cible était perdue avant qu'on puisse
      // oublier le tracé, qui restait sur l'appareil sans tracé.
      expect(repo.sketches, isEmpty);
      expect(editor.state.draft, isNull);
    });

    test("quitter l'outil laisse le tracé sur l'appareil", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;

      editor.dispatch(.forgetInMemory());
      await editor.writes;

      expect(editor.state.draft, isNull);
      expect(repo.sketches, hasLength(1));
    });
  });

  group('une branche', () {
    late StoredSketch host;

    /// Un tracé gardé, puis une branche partie de son premier sommet : un
    /// calque neuf, qui tient à lui.
    Future<(StoredSketch, Id<StoredEdge>)> branched() async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      host = repo.sketches.single;

      editor.dispatch(
        .start(
          StoredSketchAnchor(
            sketchId: host.id,
            spot: SketchVertexSpot(edgeId: host.edges.single.id, vertex: 1),
            point: _w(1, 0),
          ),
        ),
      );
      _stroke(editor, [_w(1, 1), _w(1, 2)]);
      await editor.writes;
      final at = editor.state.target!;
      return (repo.sketches.firstWhere((p) => p.id == at.sketchId), at.edgeId);
    }

    test("s'écrit dans un calque neuf, sans toucher à son hôte", () async {
      final (sketch, branch) = await branched();
      expect(repo.sketches, hasLength(2));
      expect(sketch.id, isNot(host.id));
      // L'hôte n'est pas coupé : plus de fourche.
      expect(
        repo.sketches.firstWhere((p) => p.id == host.id).edges,
        hasLength(1),
      );
      final edge = sketch.edges.single;
      expect(edge.id, branch);
      expect(sketch.node(edge.from).point, const LatLng(0, 1));
    });

    test('se reprend par son départ', () async {
      final (sketch, branch) = await branched();

      final draft = await editor.loadSketch(sketch.id, branch);
      expect(draft, isNotNull);
      // Son ancre désigne son propre départ, pas la route.
      expect(draft!.startAnchor, isA<StoredSketchAnchor>());
      // Le crayon repart de là où elle commence.
      expect(draft.startAnchor.point.value, const Offset(1, 0));
    });

    test('reprise, elle réécrit son arête sans en ajouter', () async {
      final (sketch, branch) = await branched();
      final draft = await editor.loadSketch(sketch.id, branch);

      editor.dispatch(.adopt(draft!));
      _stroke(editor, [_w(1, 3)]);
      await editor.writes;

      expect(repo.sketches, hasLength(2));
      expect(
        repo.sketches.firstWhere((p) => p.id == sketch.id).edges,
        hasLength(1),
      );
      expect(editor.state.target!.edgeId, branch);
    });

    test("l'effacer laisse son hôte tel quel", () async {
      await branched();

      editor.dispatch(.clear());
      await editor.writes;

      expect(repo.sketches, hasLength(1));
      expect(repo.sketches.single.id, host.id);
      expect(repo.sketches.single.edges, hasLength(1));
    });
  });

  group('repasser sur un tracé gardé', () {
    /// Un tracé gardé de quatre sommets : l'ancre, puis trois points.
    Future<StoredSketch> kept() async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      return repo.sketches.single;
    }

    /// Les longitudes de l'intérieur de l'arête : lisible, et c'est là que le
    /// redessin opère.
    List<double> interior() => [
      for (final p in repo.sketches.single.edges.single.points) p.longitude,
    ];

    /// Part de l'arête au sommet [from], dessine [points], se lève sur elle
    /// en [to].
    void redraw(
      StoredSketch sketch,
      double from,
      List<WorldOffset> points,
      double to,
    ) {
      final edge = sketch.edges.single.id;
      editor.dispatch(
        .startOnSketch(sketchId: sketch.id, edgeId: edge, position: from),
      );
      for (final p in points) {
        editor.dispatch(.extend(p));
      }
      editor.dispatch(.releaseOn(edge, to));
    }

    test(
      "rester sur l'arête la redessine entre le départ et l'arrivée",
      () async {
        final sketch = await kept();
        final edge = sketch.edges.single.id;
        editor.dispatch(
          .startOnSketch(sketchId: sketch.id, edgeId: edge, position: 1),
        );
        editor.dispatch(.alongSketch(_w(1.5, 0.1), position: 1.5));
        editor.dispatch(.alongSketch(_w(2.5, 0.1), position: 2.5));
        editor.dispatch(.releaseOn(edge, 3));
        await editor.writes;

        expect(repo.sketches.single.edges, hasLength(1));
        expect(interior(), [1, 1.5, 2.5]);
      },
    );

    test("la branche part d'où le doigt a quitté l'arête", () async {
      final sketch = await kept();
      final edge = sketch.edges.single.id;
      editor.dispatch(
        .startOnSketch(sketchId: sketch.id, edgeId: edge, position: 1),
      );
      // Le doigt suit l'arête jusqu'au sommet 2, puis la quitte.
      editor.dispatch(.alongSketch(_w(2, 0.1), position: 2));
      editor.dispatch(.offSketch(_w(2, 3)));
      editor.dispatch(.offSketch(_w(2, 6)));
      editor.dispatch(.release());
      await editor.writes;

      // Un calque neuf, qui part du sommet 2 où le doigt a quitté l'arête :
      // ce que le doigt a suivi n'y est pas.
      expect(repo.sketches, hasLength(2));
      final layer = repo.sketches.firstWhere((p) => p.id != sketch.id);
      final branch = layer.edges.single;
      expect(layer.node(branch.from).point, const LatLng(0, 2));
      expect([for (final p in branch.points) p.latitude], [3]);
    });

    test("rester sur l'arête et se lever au départ ne fait rien", () async {
      final sketch = await kept();
      final edge = sketch.edges.single.id;
      editor.dispatch(
        .startOnSketch(sketchId: sketch.id, edgeId: edge, position: 1),
      );
      editor.dispatch(.alongSketch(_w(1.1, 0.1), position: 1.1));
      editor.dispatch(.releaseOn(edge, 1.2));
      await editor.writes;

      expect(interior(), [1, 2]);
      expect(editor.state.draft, isNull);
    });

    test('un bout de branche se prolonge sans fourcher', () async {
      final sketch = await kept();
      editor.dispatch(
        .continueSketch(sketchId: sketch.id, edgeId: sketch.edges.single.id),
      );
      _stroke(editor, [_w(4, 0)]);
      await editor.writes;

      expect(repo.sketches, hasLength(1));
      expect(repo.sketches.single.edges, hasLength(1));
      expect(interior(), [1, 2, 3]);
    });

    test("revenir sur l'arête remplace ce qui est entre les deux", () async {
      final sketch = await kept();
      expect(interior(), [1, 2]);

      redraw(sketch, 1, [_w(1.5, 5)], 3);
      await editor.writes;

      // Le sommet 2 a laissé la place au trait neuf ; le reste est intact,
      // et rien n'a fourché.
      expect(repo.sketches, hasLength(1));
      expect(interior(), [1, 1.5]);
      expect(editor.state.draft, isNull);
    });

    test("à rebours, le trait est retourné dans le sens de l'arête", () async {
      final sketch = await kept();

      redraw(sketch, 3, [_w(2.5, 5), _w(1.5, 5)], 1);
      await editor.writes;

      expect(interior(), [1, 1.5, 2.5]);
    });

    test('se lever ailleurs fait un calque neuf', () async {
      final sketch = await kept();
      final edge = sketch.edges.single.id;
      editor.dispatch(
        .startOnSketch(sketchId: sketch.id, edgeId: edge, position: 2),
      );
      _stroke(editor, [_w(2, 3), _w(2, 6)]);
      await editor.writes;

      // L'hôte n'est pas coupé ; le calque tient à lui.
      expect(repo.sketches, hasLength(2));
      expect(
        repo.sketches.firstWhere((p) => p.id == sketch.id).edges,
        hasLength(1),
      );
    });

    test("un redessin s'annule d'un seul geste", () async {
      final sketch = await kept();
      redraw(sketch, 1, [_w(1.5, 5)], 3);
      await editor.writes;

      editor.undo();
      await editor.writes;
      expect(interior(), [1, 2]);
    });
  });

  group('les tracés gardés', () {
    test("se reprennent tels qu'ils ont été dessinés", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final sketch = repo.sketches.single;

      final draft = await editor.loadSketch(sketch.id, sketch.edges.single.id);
      expect(draft, isNotNull);
      expect(
        [for (final p in draft!.points) p.value],
        [const Offset(1, 0), const Offset(2, 0)],
      );
      expect(draft.target, (
        sketchId: sketch.id,
        edgeId: sketch.edges.single.id,
      ));
    });

    test('un sommet du tracé ancre une branche', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final sketch = repo.sketches.single;

      // La polyligne de l'arête : l'ancre, puis les deux points dessinés.
      final at = editor.sketchAnchorAt(
        sketchId: sketch.id,
        edgeId: sketch.edges.single.id,
        position: 1.4,
      );
      expect(at, isNotNull);
      // Au sommet le plus proche, et pas entre deux.
      expect(
        at!.spot,
        SketchVertexSpot(edgeId: sketch.edges.single.id, vertex: 1),
      );
      expect(at.point.value, const Offset(1, 0));
    });
  });

  group('annuler et rétablir', () {
    /// Les points de l'unique arête gardée, nœuds compris, en (x, y).
    List<Offset> kept() {
      final sketch = repo.sketches.single;
      final edge = sketch.edges.single;
      return [
        for (final p in [...edge.points, sketch.node(edge.to).point])
          Offset(p.longitude, p.latitude),
      ];
    }

    test('annuler un trait le défait, et le tracé repart de là', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      _stroke(editor, [_w(3, 0), _w(4, 0)]);
      await editor.writes;

      editor.undo();
      await editor.writes;
      expect(kept(), [const Offset(1, 0), const Offset(2, 0)]);
      expect(
        [for (final p in editor.state.draft!.points) p.value],
        [const Offset(1, 0), const Offset(2, 0)],
      );

      // Le trait suivant prolonge ce qui reste, dans la même arête.
      _stroke(editor, [_w(5, 0)]);
      await editor.writes;
      expect(repo.sketches, hasLength(1));
      expect(kept(), [
        const Offset(1, 0),
        const Offset(2, 0),
        const Offset(5, 0),
      ]);
      // Le trait défait est perdu : rien à rétablir.
      expect(editor.history.state.canRedo, isFalse);
    });

    test(
      'annuler le premier trait oublie le tracé, rétablir le rend',
      () async {
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0)]);
        await editor.writes;

        editor.undo();
        await editor.writes;
        expect(repo.sketches, isEmpty);
        // Le crayon revient à son ancre.
        expect(editor.state.draft!.points, isEmpty);

        editor.redo();
        await editor.writes;
        expect(kept(), [const Offset(1, 0), const Offset(2, 0)]);
        expect(editor.state.draft!.points, hasLength(2));
      },
    );

    test('la gomme efface au lever du doigt, et s\'annule', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());

      editor.dispatch(.rubThrough([_w(2, 0)], radius: 0.1));
      // À l'écran seulement, tant que le doigt est posé.
      expect(kept(), hasLength(3));
      final shown = editor.state.rub!.shown.single.edges.single.points;
      expect(shown, [const LatLng(0, 1)]);

      editor.dispatch(.endRub());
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
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      editor.undo();
      await editor.writes;
      editor.redo();
      await editor.writes;
      expect(editor.history.state.canRedo, isFalse);

      editor.dispatch(.rubThrough([_w(9, 9)], radius: 0.1));
      editor.dispatch(.endRub());
      await editor.writes;

      editor.undo();
      await editor.writes;
      // C'est le trait qui s'est défait, pas un coup de gomme vide.
      expect(repo.sketches, isEmpty);
    });

    test('effacer le tracé oublie l\'historique', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      expect(editor.history.state.canUndo, isTrue);

      editor.dispatch(.clear());
      await editor.writes;
      expect(editor.history.state.canUndo, isFalse);
    });
  });

  group('recaler les coutures de la gomme', () {
    test('la gomme retient le segment droit qu\'elle a tiré', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());

      editor.dispatch(.rubThrough([_w(2, 0)], radius: 0.1));
      editor.dispatch(.endRub());
      await editor.writes;

      final seam = editor.state.seams.single;
      expect(seam.from, const LatLng(0, 1));
      expect(seam.to, const LatLng(0, 3));
    });

    test('la baguette remplace la couture, et s\'annule', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      editor.dispatch(.rubThrough([_w(2, 0)], radius: 0.1));
      editor.dispatch(.endRub());
      await editor.writes;

      final seam = editor.state.seams.single;
      editor.dispatch(
        .snapSeams([
          (seam, const [LatLng(1, 2)]),
        ]),
      );
      await editor.writes;
      expect(editor.state.seams, isEmpty);
      final edge = repo.sketches.single.edges.single;
      expect(edge.points, [const LatLng(0, 1), const LatLng(1, 2)]);
      expect(repo.sketches.single.node(edge.to).point, const LatLng(0, 3));

      editor.undo();
      await editor.writes;
      expect(repo.sketches.single.edges.single.points, [const LatLng(0, 1)]);
    });
  });

  group('lignes', () {
    Future<StoredSketch> kept() async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      return repo.sketches.single;
    }

    test('une ligne est un calque neuf, libre', () async {
      final host = await kept();
      editor.dispatch(
        .drawLine(from: _w(1.5, 0), joints: [_w(1.5, 2), _w(3, 3)]),
      );
      await editor.writes;

      expect(repo.sketches, hasLength(2));
      // Le sketch d'origine n'a pas bougé.
      expect(
        repo.sketches.firstWhere((p) => p.id == host.id).edges.single.points,
        host.edges.single.points,
      );
      final line = repo.sketches.firstWhere((p) => p.id != host.id);
      final edge = line.edges.single;
      expect(line.node(edge.from).point, const LatLng(0, 1.5));
      expect(edge.points, [const LatLng(2, 1.5)]);
      expect(line.node(edge.to).point, const LatLng(3, 3));

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(1));
    });

    test("une ligne qui s'arrête sur un sketch finit sur ce point", () async {
      final host = await kept();
      editor.dispatch(
        .drawLine(from: _w(1, 0), joints: [_w(2, 2)], end: _w(3.5, 0)),
      );
      await editor.writes;

      final line = repo.sketches.firstWhere((p) => p.id != host.id);
      final edge = line.edges.single;
      expect(edge.points, [const LatLng(2, 2)]);
      expect(line.node(edge.to).point, const LatLng(0, 3.5));
    });
  });

  group("l'outil ligne", () {
    const id = Id<StoredSketch>('ligne');
    List<LatLng> line() => repo.sketches.single.line;

    test('deux points font un calque ligne, qui s\'annule', () async {
      editor.dispatch(.startLine(id, _w(0, 0), _w(2, 0)));
      await editor.writes;
      expect(repo.sketches.single.id, id);
      expect(line(), const [LatLng(0, 0), LatLng(0, 2)]);
      expect(repo.sketches.single.edge.sources, const [
        StoredSpan(0, GeometrySource.lined),
      ]);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, isEmpty);
    });

    test('poser, déplacer, ajouter et retirer des points', () async {
      editor.dispatch(.startLine(id, _w(0, 0), _w(4, 0)));
      editor.dispatch(.insertLinePoint(id, 1, _w(2, 0)));
      await editor.writes;
      expect(line(), const [LatLng(0, 0), LatLng(0, 2), LatLng(0, 4)]);

      editor.dispatch(.moveLinePoint(id, 0, _w(0, 1)));
      editor.dispatch(.insertLinePoint(id, 2, _w(3, 1)));
      await editor.writes;
      expect(line(), const [
        LatLng(1, 0),
        LatLng(0, 2),
        LatLng(1, 3),
        LatLng(0, 4),
      ]);

      editor.dispatch(.removeLinePoint(id, 1));
      await editor.writes;
      expect(line(), const [LatLng(1, 0), LatLng(1, 3), LatLng(0, 4)]);

      editor.undo();
      await editor.writes;
      expect(line(), hasLength(4));
    });

    test('une ligne de moins de deux points disparaît', () async {
      editor.dispatch(.startLine(id, _w(0, 0), _w(2, 0)));
      editor.dispatch(.removeLinePoint(id, 0));
      await editor.writes;
      expect(repo.sketches, isEmpty);
    });

    const other = Id<StoredSketch>('autre');

    test('un bout lâché sur celui d\'une ligne de même mobilité les joint, '
        'et s\'annule', () async {
      editor.dispatch(.startLine(id, _w(0, 0), _w(2, 0)));
      editor.dispatch(.startLine(other, _w(4, 1), _w(3, 0)));
      await editor.writes;

      // Le départ de la première sur le départ de la seconde.
      editor.dispatch(.joinLines(id, 0, other, 0));
      await editor.writes;
      expect(repo.sketches.single.id, id);
      expect(line(), const [LatLng(0, 2), LatLng(1, 4), LatLng(0, 3)]);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(2));
    });

    test(
      'de mobilités différentes, le bout se pose seulement sur l\'autre',
      () async {
        editor.dispatch(.chooseMobility(MobilityType.bike));
        editor.dispatch(.startLine(id, _w(0, 0), _w(2, 0)));
        editor.dispatch(.chooseMobility(MobilityType.train));
        editor.dispatch(.startLine(other, _w(3, 0), _w(4, 1)));
        await editor.writes;

        editor.dispatch(.joinLines(id, 1, other, 0));
        await editor.writes;
        expect(repo.sketches, hasLength(2));
        final sketch = repo.sketches.firstWhere((p) => p.id == id);
        expect(sketch.line, const [LatLng(0, 0), LatLng(0, 3)]);
      },
    );
  });

  group('calcul', () {
    test("l'itinéraire calculé devient un calque neuf, et s'annule", () async {
      final failure = await editor.computeLine(const [
        LatLng(0, 0),
        LatLng(0, 2),
      ]);
      await editor.writes;

      expect(failure, isNull);
      final edge = repo.sketches.single.edges.single;
      expect(edge.points, [const LatLng(1, 1)]);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, isEmpty);
    });
  });

  group('calques', () {
    Future<StoredSketch> kept() async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      return repo.sketches.single;
    }

    test('supprimer un calque le retire en entier, et s\'annule', () async {
      final host = await kept();
      editor.dispatch(.dropSketch(host.id));
      await editor.writes;
      expect(repo.sketches, isEmpty);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(1));
    });
  });

  group('pins et arêtes désignées', () {
    test("un pin déplacé s'annule et se rétablit", () async {
      final pin = PinId('p');
      const from = (
        position: LatLng(0, 0),
        poi: (id: 'way/42', category: 'camping', name: 'Camping du Lac'),
      );
      const to = (position: LatLng(1, 1), poi: null);
      editor.history.recordAfter(PinMoveStep(pin: pin, from: from, to: to));
      await editor.writes;
      expect(editor.history.state.canUndo, isTrue);

      editor.undo();
      await editor.writes;
      expect(editor.history.movedPins.last, (pin, from));

      editor.redo();
      await editor.writes;
      expect(editor.history.movedPins.last, (pin, to));
    });

    test("supprimer un calque désigné s'annule", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());
      final sketch = repo.sketches.single;

      editor.dispatch(.dropSketch(sketch.id));
      await editor.writes;
      expect(repo.sketches, isEmpty);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(1));
    });
  });

  group('une mobilité par calque', () {
    test(
      'changer de mobilité en cours de tracé ouvre un calque neuf au bout',
      () async {
        editor.dispatch(.chooseMobility(MobilityType.bike));
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0)]);
        await editor.writes;
        final first = repo.sketches.single;

        editor.dispatch(.chooseMobility(MobilityType.train));
        await editor.writes;
        _stroke(editor, [_w(3, 0), _w(4, 0)]);
        await editor.writes;

        expect(repo.sketches, hasLength(2));
        final host = repo.sketches.firstWhere((p) => p.id == first.id);
        expect(host.edges.single.mobilities.map((s) => s.value), [
          MobilityType.bike,
        ]);
        final next = repo.sketches.firstWhere((p) => p.id != first.id);
        final edge = next.edges.single;
        expect(next.node(edge.from).point, const LatLng(0, 2));
        expect(edge.mobilities.map((s) => s.value), [MobilityType.train]);
      },
    );

    test('le crayon repris sur le bout du calque fermé garde la nouvelle '
        'mobilité', () async {
      editor.dispatch(.chooseMobility(MobilityType.walk));
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final first = repo.sketches.single;

      editor.dispatch(.chooseMobility(MobilityType.bike));
      await editor.writes;
      // Le bout du calque fermé est sous le crayon : c'est lui qu'on saisit.
      editor.dispatch(
        .continueSketch(sketchId: first.id, edgeId: first.edges.single.id),
      );
      _stroke(editor, [_w(3, 0), _w(4, 0)]);
      await editor.writes;

      expect(editor.state.mobility, MobilityType.bike);
      expect(repo.sketches, hasLength(2));
      final host = repo.sketches.firstWhere((p) => p.id == first.id);
      expect(host.line, first.line);
      final next = repo.sketches.firstWhere((p) => p.id != first.id);
      expect(next.edges.single.mobilities.map((s) => s.value), [
        MobilityType.bike,
      ]);
    });

    test(
      'revenu à la mobilité du calque fermé, son bout le prolonge',
      () async {
        editor.dispatch(.chooseMobility(MobilityType.walk));
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0)]);
        await editor.writes;
        final first = repo.sketches.single;

        editor.dispatch(.chooseMobility(MobilityType.bike));
        await editor.writes;
        editor.dispatch(.chooseMobility(MobilityType.walk));
        editor.dispatch(
          .continueSketch(sketchId: first.id, edgeId: first.edges.single.id),
        );
        _stroke(editor, [_w(3, 0)]);
        await editor.writes;

        expect(repo.sketches, hasLength(1));
        expect(repo.sketches.single.line.last, const LatLng(0, 3));
      },
    );

    test('choisir la même mobilité ne coupe rien', () async {
      editor.dispatch(.chooseMobility(MobilityType.bike));
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0)]);
      await editor.writes;
      editor.dispatch(.chooseMobility(MobilityType.bike));
      _stroke(editor, [_w(2, 0)]);
      await editor.writes;
      expect(repo.sketches, hasLength(1));
    });
  });

  group('plusieurs calques à la fois', () {
    StoredSketch line(String id, double from, double to) =>
        StoredSketch.singleEdge(
          id: Id<StoredSketch>(id),
          startPoint: LatLng(45, from),
          points: [LatLng(45, to)],
          sources: const [StoredSpan(0, GeometrySource.drawn)],
          mobilities: const [StoredSpan(0, MobilityType.bike)],
          updatedAt: DateTime(2026, 12, 14),
        );

    setUp(() {
      repo.seed([
        line('a', 6.0, 6.1),
        line('b', 6.2, 6.3),
        line('c', 6.1, 6.2),
      ]);
    });

    test(
      'trois calques bout à bout se fondent en un, et s\'annulent',
      () async {
        expect(editor.dispatch(.mergeAll([Id('a'), Id('b'), Id('c')])), isTrue);
        await editor.writes;
        expect(repo.sketches.single.id, Id<StoredSketch>('a'));
        expect(repo.sketches.single.line.last, const LatLng(45, 6.3));

        editor.undo();
        await editor.writes;
        expect(repo.sketches, hasLength(3));
      },
    );

    test('un calque qui ne touche pas les autres : rien ne fond', () {
      repo.seed([line('far', 7.0, 7.1)]);
      expect(editor.dispatch(.mergeAll([Id('a'), Id('far')])), isFalse);
    });

    test('un calque fondu dans un autre : un seul pas', () async {
      expect(editor.dispatch(.mergeInto(Id('c'), Id('a'))), isTrue);
      await editor.writes;
      expect(repo.sketches.map((p) => p.id.value), unorderedEquals(['a', 'b']));

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(3));
    });

    test('des calques qui ne se touchent pas ne se fondent pas', () async {
      expect(editor.dispatch(.mergeInto(Id('b'), Id('a'))), isFalse);
      await editor.writes;
      expect(repo.sketches, hasLength(3));
      expect(editor.history.state.canUndo, isFalse);
    });

    test('supprimer plusieurs calques est un seul pas', () async {
      editor.dispatch(.dropSketches([Id('a'), Id('b')]));
      await editor.writes;
      expect(repo.sketches.single.id, Id<StoredSketch>('c'));

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(3));
    });

    test('supprimer des calques avec leur dossier est un seul pas, qui remet '
        'les deux', () async {
      const before = (
        order: <String>[],
        compositions: <StoredComposition>[],
        folders: [
          LayerFolder(id: 'f', layers: ['a', 'b']),
        ],
      );
      const after = (
        order: <String>[],
        compositions: <StoredComposition>[],
        folders: <LayerFolder>[],
      );
      editor.dispatch(
        .dropSketches(
          [Id('a'), Id('b')],
          along: (before: before, after: after),
        ),
      );
      await editor.writes;
      expect(editor.history.state.canUndo, isTrue);

      editor.undo();
      await editor.writes;
      expect(repo.sketches, hasLength(3));
      expect(editor.history.restoredLayers.single, before);
      expect(editor.history.state.canUndo, isFalse);

      editor.redo();
      await editor.writes;
      expect(repo.sketches.single.id, Id<StoredSketch>('c'));
      expect(editor.history.restoredLayers.last, after);
    });
  });

  group("recaler les traits", () {
    List<SketchSection> on(List<WorldOffset> points) => [
      SketchSection(points: points, source: GeometrySource.matched),
    ];
    List<double> line() {
      final sketch = repo.sketches.single;
      return [for (final p in sketch.lineOf(sketch.edges.single)) p.longitude];
    }

    test('chaque trait levé est annoncé une fois, et lui seul', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      _stroke(editor, [_w(3, 0)]);
      editor.dispatch(const .release());
      await editor.writes;

      expect(editor.strokes, hasLength(2));
      expect(editor.strokes.last.from.value, const Offset(2, 0));
      expect(editor.strokes.last.points, hasLength(1));
    });

    test('un pas de plus, et Annuler rend le trait dessiné', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      editor.dispatch(.snap(editor.strokes.single, on([_w(1.5, 0)])));
      await editor.writes;
      expect(line(), [0, 1.5]);

      editor.undo();
      await editor.writes;
      expect(line(), [0, 1, 2]);
      // Annulé, il ne repart pas tout seul.
      expect(editor.strokes, hasLength(1));

      editor.undo();
      await editor.writes;
      expect(repo.sketches, isEmpty);
    });

    test('un résultat tardif se pose sous le trait suivant', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      _stroke(editor, [_w(3, 0)]);
      editor.dispatch(.snap(editor.strokes.first, on([_w(1.5, 0)])));
      await editor.writes;
      expect(line(), [0, 1.5, 3]);
      _stroke(editor, [_w(4, 0)]);
      await editor.writes;
      expect(line(), [0, 1.5, 3, 4]);
    });

    test('refusé sous le doigt, accepté une fois levé', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      editor.dispatch(.extend(_w(3, 0)));
      final snap = SketchIntent.snap(editor.strokes.first, on([_w(1.5, 0)]));
      expect(editor.dispatch(snap), isFalse);
      editor.dispatch(const .release());
      expect(editor.dispatch(snap), isTrue);
      await editor.writes;
      expect(line(), [0, 1.5, 3]);
    });

    test('un trait annulé entre-temps ne revient pas', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0)]);
      await editor.writes;
      _stroke(editor, [_w(2, 0)]);
      await editor.writes;
      editor.undo();
      await editor.writes;
      editor.dispatch(.snap(editor.strokes.last, on([_w(9, 0)])));
      await editor.writes;
      expect(line(), [0, 1]);
    });

    test("l'outil quitté, le trait gardé est recalé quand même", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      editor.dispatch(const .forgetInMemory());
      editor.dispatch(.snap(editor.strokes.single, on([_w(1.5, 0)])));
      await editor.writes;
      expect(line(), [0, 1.5]);
      expect(editor.state.draft, isNull);
    });

    test('mobilité changée : le crayon suit le bout recalé', () async {
      editor.dispatch(.chooseMobility(MobilityType.bike));
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      editor.dispatch(.chooseMobility(MobilityType.train));
      await editor.writes;
      editor.dispatch(.snap(editor.strokes.single, on([_w(2, 1)])));
      await editor.writes;
      expect(editor.state.draft!.tip.value, const Offset(2, 1));
      expect(editor.state.mobility, MobilityType.train);
    });

    test('une portion redessinée se recale, ses bouts gardés', () async {
      for (final (from, to) in [(1.0, 3.0), (3.0, 1.0)]) {
        repo = _Repo();
        editor = _Editor(repo);
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0), _w(4, 0)]);
        await editor.writes;
        editor.dispatch(const .forgetInMemory());
        final sketch = repo.sketches.single;
        final edge = sketch.edges.single.id;
        editor.dispatch(
          .startOnSketch(sketchId: sketch.id, edgeId: edge, position: from),
        );
        final drawn = [_w(1.4, 1), _w(2.6, 1)];
        for (final p in from < to ? drawn : drawn.reversed) {
          editor.dispatch(.extend(p));
        }
        editor.dispatch(.releaseOn(edge, to));
        final stroke = editor.strokes.last;
        expect(stroke.from.value, const Offset(1, 0));
        expect(stroke.points.first.value.dx, 1.4);

        editor.dispatch(.snap(stroke, on([_w(2.2, 1)])));
        await editor.writes;
        expect(line(), [0, 1, 2.2, 3, 4]);
      }
    });
  });

  group('dans quel calque va le trait', () {
    PencilAim? aim() => PencilAim.of(editor.state, repo.sketches);

    test('calque neuf, puis ce calque, jusqu\'à ce qu\'on l\'annule', () async {
      expect(aim(), isNull);
      editor.dispatch(.start(_anchor));
      expect(aim(), const AimNew());
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      expect(aim(), AimContinue(repo.sketches.single.id));
      editor.undo();
      await editor.writes;
      expect(aim(), const AimNew());
    });

    test('changer de mobilité annonce un calque à la suite', () async {
      editor.dispatch(.chooseMobility(MobilityType.bike));
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final id = repo.sketches.single.id;
      editor.dispatch(.chooseMobility(MobilityType.train));
      await editor.writes;
      expect(aim(), AimNew(from: id, atEnd: true));
      editor.dispatch(.chooseMobility(MobilityType.bike));
      expect(aim(), AimContinue(id));
    });

    test(
      'parti d\'un tracé : redessin sur lui, calque neuf ailleurs',
      () async {
        editor.dispatch(.start(_anchor));
        _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
        await editor.writes;
        editor.dispatch(const .forgetInMemory());
        final sketch = repo.sketches.single;
        editor.dispatch(
          .startOnSketch(
            sketchId: sketch.id,
            edgeId: sketch.edges.single.id,
            position: 1,
          ),
        );
        editor.dispatch(.alongSketch(_w(1.5, 0), position: 1.5));
        expect(aim(), AimRedraw(sketch.id));
        editor.dispatch(.offSketch(_w(1.6, 2)));
        expect(aim(), AimNew(from: sketch.id));
        // Revenu dessus : il la redessine.
        editor.dispatch(.alongSketch(_w(2, 0), position: 2));
        expect(aim(), AimRedraw(sketch.id));
        editor.dispatch(.offSketch(_w(2, 2)));
        expect(aim(), AimNew(from: sketch.id));
      },
    );
  });

  group('le reste des intentions', () {
    test('le crayon se sème sans remplacer un choix', () {
      editor.dispatch(.seedMobility(MobilityType.train));
      expect(editor.state.mobility, MobilityType.train);
      editor.dispatch(.chooseMobility(MobilityType.bike));
      editor.dispatch(.seedMobility(MobilityType.train));
      expect(editor.state.mobility, MobilityType.bike);
    });

    test("un échec reste sur le tracé jusqu'au geste suivant", () {
      editor.dispatch(.start(_anchor));
      editor.dispatch(.fail(UnexpectedFailure(message: 'routeur')));
      expect(editor.state.draft!.lastFailure, isNotNull);
      editor.dispatch(.extend(_w(1, 0)));
      expect(editor.state.draft!.lastFailure, isNull);
    });

    test("la gomme reprise par le système n'efface rien", () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0), _w(3, 0)]);
      await editor.writes;
      editor.dispatch(.forgetInMemory());

      editor.dispatch(.rubThrough([_w(2, 0)], radius: 0.1));
      editor.dispatch(.cancelRub());
      expect(editor.state.rub!.shown.single.edges.single.points, hasLength(2));
      editor.dispatch(.endRub());
      await editor.writes;
      expect(repo.sketches.single.edges.single.points, hasLength(2));

      editor.dispatch(.forgetRub());
      expect(editor.state.rub, isNull);
    });

    test('la route qui avance sur les tracés oublie leur historique', () async {
      editor.dispatch(.start(_anchor));
      _stroke(editor, [_w(1, 0), _w(2, 0)]);
      await editor.writes;
      final before = repo.layersRepo.reads;

      editor.dispatch(.routeMovedSketches());
      expect(editor.history.state.canUndo, isFalse);
      await editor.writes;
      // Les tracés sont relus au serveur.
      expect(repo.layersRepo.reads, before + 1);
    });
  });
}
