import 'dart:async';

import 'package:latlong2/latlong.dart';

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/bridge/sketch_restore.dart';
import 'package:path_editor/src/bridge/draft_write.dart';
import 'package:path_editor/src/draft/draft_step.dart';
import 'package:path_editor/src/draft/sketch_anchor.dart';
import 'package:path_editor/src/draft/sketch_draft.dart';
import 'package:path_editor/src/draft/sketch_projector.dart';
import 'package:path_editor/src/editor/sketch_step.dart';
import 'package:path_editor/src/editor/sketch_editor_state.dart';
import 'package:path_editor/src/eraser/sketch_rub.dart';
import 'package:path_editor/src/geometry/sketch_merge.dart';
import 'package:path_editor/src/layers/layer_editor.dart';
import 'package:path_editor/src/layers/store/layers_store_editor.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/model/routing_failure.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

part 'sketch_intent.dart';
part 'sketch_effect.dart';
part 'sketch_transition.dart';

/// L'édition des tracés d'un propriétaire [K] (un voyage, pour l'app) : le
/// tracé en cours, et ceux qui sont gardés.
///
/// Une machine d'états, sur le modèle de `ModeMachine` (map_engine) : les
/// gestes lui envoient des [SketchIntent] par [dispatch], [sketchTransition] en
/// tire l'état d'après ([SketchEditorState]) et les effets à lancer ([SketchEffect]),
/// et l'éditeur pose l'état puis exécute les effets dans la file de
/// l'historique. Tout ce qui se décide est dans la transition, pure ; ici il
/// ne reste que l'exécution.
///
/// Un mixin que l'application monte sur un provider en lui fournissant ses
/// dépendances. Il ne passe pas par la file de mutations : les tracés ne sont
/// pas la route, et leur dépôt ordonne ses écritures.
///
/// Les gestes lui parlent par intentions — `.release()`, `.erase(n)` — et non
/// en lui passant un tracé : lui seul sait ce qu'il tient, et lui seul décide
/// ce qui mérite le disque. C'est aussi pourquoi [dispatch] est synchrone :
/// un trait doit suivre le doigt pendant qu'un itinéraire se calcule.
mixin SketchEditor<K> implements StateWriter<SketchEditorState>, SketchReading {
  /// À qui sont les tracés.
  K get owner;

  /// Les calques gardés : l'éditeur y lit les tracés et y écrit. La carte suit
  /// cet état, il n'y a rien à lui dire de relire.
  LayersStoreEditor<K> get layers;

  /// Les tracés gardés, tels que l'état des calques les tient maintenant.
  @override
  List<StoredSketch> get keptSketches => layers.state.sketches;

  /// L'historique : le crayon et la gomme y rangent leurs pas, et leurs
  /// écritures passent par sa file.
  SketchRecorder get history;

  /// Un trait vient d'être achevé. Qui sait le recaler répond plus tard par
  /// [SketchIntent.snap].
  void strokeDrawn(DrawnStroke stroke) {}

  /// [stroke] est toujours là tel qu'il a été dessiné : ni annulé, ni effacé,
  /// ni déjà recalé.
  bool holds(DrawnStroke stroke) =>
      (state.draft?.holds(stroke) ?? false) ||
      keptSketches.any(
        (sketch) => sketch.edges.any(
          (e) => sketch.draftOf(e, projector: projector).holds(stroke),
        ),
      );

  /// Ce que [strokes] sont devenus dans les tracés gardés : leurs points qui
  /// s'y suivent encore, chaque suite en un seul trait. Un trait dont une
  /// portion a été redessinée par un autre ne fait qu'un avec lui.
  List<DrawnStroke> standing(List<DrawnStroke> strokes) {
    final drawn = [for (final s in strokes) ...s.points];
    final out = <DrawnStroke>[];
    for (final sketch in keptSketches) {
      for (final edge in sketch.edges) {
        final draft = sketch.draftOf(edge, projector: projector);
        var from = draft.startAnchor.point;
        var run = <WorldOffset>[];
        void close() {
          if (run.isEmpty) return;
          out.add(
            DrawnStroke(from: from, points: run, mobility: sketch.mobility),
          );
          run = [];
        }

        for (final p in draft.points) {
          if (drawn.any((d) => samePoint(d, p))) {
            run.add(p);
          } else {
            close();
            from = p;
          }
        }
        close();
      }
    }
    return out;
  }

  // --- La machine ---------------------------------------------------------

  /// Envoie [action] : l'état change dans ce tour-ci, les écritures suivent
  /// dans la file de l'historique. Faux si l'action a été refusée (voir
  /// [sketchTransition]) : rien n'a alors changé.
  bool dispatch(SketchIntent action) {
    final t = sketchTransition(state, action, this);
    if (t == null) return false;
    final before = _chain;
    _commit(t);
    for (final effect in t.effects) {
      _run(effect, before);
    }
    return true;
  }

  /// Calcule l'itinéraire qui passe par [points], dans la mobilité du crayon,
  /// et en fait un calque neuf. Un pas de l'historique.
  ///
  /// Rend la raison si le routeur a échoué (le calque garde alors [points]
  /// tels quels), ou l'erreur de l'écriture.
  Future<RoutingFailure?> computeLine(List<LatLng> points) {
    final action = SketchComputeLine(points);
    dispatch(action);
    return action.result;
  }

  /// Pose l'état d'après. Une action qui n'a rien changé rend l'état tel
  /// quel : il n'y a alors rien à redessiner.
  void _commit(SketchTransition t) {
    final next = t.next;
    // Un tracé qui ne part plus de la même ancre est un autre tracé.
    if (t.opens ||
        !identical(next.draft?.startAnchor, state.draft?.startAnchor)) {
      _chain = Object();
    }
    if (!identical(next, state)) state = next;
  }

  /// Exécute [effect]. [before] : la chaîne du tracé d'avant la transition,
  /// pour ce qui oublie ce qu'il gardait.
  void _run(SketchEffect effect, Object before) => switch (effect) {
    KeepDraft(:final draft) => _keep(draft),
    StrokeDrawn(:final stroke) => strokeDrawn(stroke),
    ForgetDraft(:final at) => () {
      history.forget();
      // Le seul moment où l'on peut encore oublier ce qui était gardé :
      // après, plus personne ne sait où il était. Une écriture encore en
      // route peut l'apprendre entre-temps : la chaîne le retrouvera.
      _forget(at, before);
    }(),
    RecordWrite(:final write, :final along) => _after(
      () => _recording(along: along, () => _execute(write)),
    ),
    CommitRub(:final rub) => _after(() async {
      final step = SketchStep.between(rub.before, rub.shown);
      await _put(step, back: false);
      history.recordSketches(step);
      dispatch(SketchSeamsLeft(seamsBetween(rub.before, rub.shown)));
    }),
    AfterWrites(:final action) => _after(() async => dispatch(action)),
    SketchesMovedElsewhere() => () {
      layers.reread().ignore();
      history.forget();
    }(),
  };

  /// Fait [write] sur les tracés tels que l'appareil les a maintenant.
  Future<void> _execute(SketchWrite write) async {
    switch (write) {
      case WriteDrawnLine(:final start, :final points, :final mobility):
        layers.save(
          StoredSketch.singleEdge(
            id: await _freeSketchId(),
            points: points,
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: [StoredSpan(0, mobility)],
            startPoint: start,
            updatedAt: DateTime.now(),
          ),
        );
      case WriteLine(:final id, :final points, :final mobility):
        layers.save(_line(id, points, mobility));
      case WriteLineEdit(:final id, :final edit):
        await _reshapeLine(id, edit);
      case WriteJoin(:final id, :final index, :final onto, :final ontoIndex):
        await _joinLines(id, index, onto, ontoIndex);
      case WriteSplice(
        :final sketchId,
        :final edgeId,
        :final from,
        :final to,
        :final points,
        :final sources,
      ):
        await _splicing(
          sketchId,
          edgeId,
          from: from,
          to: to,
          points: points,
          sources: sources,
        );
      case WriteRemoval(:final sketchIds):
        for (final id in sketchIds) {
          layers.remove(id);
        }
      case WriteMergeAll(:final sketchIds):
        final merged = mergedAll(_sketchesIn(await layers.load(), sketchIds));
        if (merged == null) return;
        layers.save(merged);
        for (final id in sketchIds.skip(1)) {
          layers.remove(id);
        }
      case WriteMergeInto(:final source, :final target):
        final now = {for (final p in await layers.load()) p.id: p};
        final merged = switch ((now[target], now[source])) {
          (final t?, final s?) => mergedInto(t, s),
          _ => null,
        };
        if (merged == null) return;
        layers.save(merged);
        layers.remove(source);
      case WriteSnap(:final stroke, :final sections):
        for (final sketch in await layers.load()) {
          for (final edge in sketch.edges) {
            final snapped = sketch
                .draftOf(edge, projector: projector)
                .snapped(stroke, sections);
            // Hors de toute chaîne : ce tracé n'est pas celui du crayon.
            if (snapped == null) continue;
            await _write(snapped, Object());
            dispatch(SketchReanchor((sketchId: sketch.id, edgeId: edge.id)));
            return;
          }
        }
      case WriteSeams(:final matched):
        await _snapSeams(matched);
      case WriteComputed(:final action, :final mobility):
        try {
          action._done.complete(
            await layers.compute(
              sketchId: await _freeSketchId(),
              points: action.points,
              mobility: mobility,
            ),
          );
        } on Object catch (e, stack) {
          action._done.completeError(e, stack);
        }
    }
  }

  Future<void> _joinLines(
    Id<StoredSketch> id,
    int index,
    Id<StoredSketch> onto,
    int ontoIndex,
  ) async {
    final sketches = await layers.load();
    final sketch = _sketchOf(sketches, id);
    final other = _sketchOf(sketches, onto);
    if (sketch == null || other == null || id == onto) return;
    if (sketch.edges.length != 1 || other.edges.length != 1) return;
    final line = sketch.line;
    final otherLine = other.line;
    if (index != 0 && index != line.length - 1) return;
    if (ontoIndex != 0 && ontoIndex != otherLine.length - 1) return;
    final at = otherLine[ontoIndex];

    if (sketch.mobility != other.mobility) {
      layers.save(
        _line(
          id,
          [...line]..[index] = at,
          sketch.mobility,
          title: sketch.title,
        ),
      );
      return;
    }
    // Le bout lâché finit la ligne, et l'autre ligne part du bout touché.
    final head = index == 0 ? line.reversed.toList() : line;
    final tail = ontoIndex == 0 ? otherLine : otherLine.reversed.toList();
    final joined = [...head.sublist(0, head.length - 1), ...tail];
    layers.save(_line(id, joined, sketch.mobility, title: sketch.title));
    layers.remove(onto);
  }

  Future<void> _reshapeLine(Id<StoredSketch> id, LineEdit edit) async {
    final sketch = _sketchOf(await layers.load(), id);
    if (sketch == null || sketch.edges.length != 1) return;
    final List<LatLng> changed;
    try {
      changed = edit.applyTo(sketch.line);
    } on RangeError {
      return;
    }
    if (changed.length < 2) {
      layers.remove(id);
    } else {
      layers.save(_line(id, changed, sketch.mobility, title: sketch.title));
    }
  }

  StoredSketch _line(
    Id<StoredSketch> id,
    List<LatLng> points,
    MobilityType mobility, {
    String? title,
  }) => StoredSketch.singleEdge(
    id: id,
    startPoint: points.first,
    points: points.sublist(1),
    sources: const [StoredSpan(0, GeometrySource.lined)],
    mobilities: [StoredSpan(0, mobility)],
    updatedAt: DateTime.now(),
    title: title,
  );

  Future<void> _snapSeams(List<(RubSeam, List<LatLng>)> todo) async {
    final sketches = {for (final p in await layers.load()) p.id: p};
    final touched = <Id<StoredSketch>>{};
    for (final (seam, points) in todo) {
      final sketch = sketches[seam.sketchId];
      final edge = sketch?.edges.where((e) => e.id == seam.edgeId).firstOrNull;
      if (sketch == null || edge == null) continue;
      if (seam.vertex + 1 > edge.pointCount - 1) continue;
      sketches[sketch.id] = sketch.withSplicedEdge(
        edge,
        from: seam.vertex,
        to: seam.vertex + 1,
        points: points,
        sources: const [StoredSpan(0, GeometrySource.matched)],
        mobilities: [StoredSpan(0, seam.mobility)],
      );
      touched.add(sketch.id);
    }
    for (final id in touched) {
      layers.save(sketches[id]!);
    }
  }

  // --- Les tracés gardés ----------------------------------------------------

  /// Le tracé de l'arête [edgeId], prêt à être adopté. Null si elle n'est
  /// plus là.
  ///
  /// Il repart du premier bout de la ligne.
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> sketchId,
    Id<StoredEdge> edgeId,
  ) async {
    final (sketch, edge) = _edgeOf(await layers.load(), (
      sketchId: sketchId,
      edgeId: edgeId,
    ));
    if (sketch == null || edge == null) return null;
    return sketch.draftOf(edge, projector: projector);
  }

  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche (voir [SketchReadingAnchors.anchorAt]).
  /// Lu dans le tour du geste, donc sur les tracés déjà lus ([keptSketches]).
  StoredSketchAnchor? sketchAnchorAt({
    required Id<StoredSketch> sketchId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) => anchorAt(sketchId: sketchId, edgeId: edgeId, position: position);

  // --- Poser l'état, puis écrire -------------------------------------------

  /// Les écritures en cours, dans la file de l'historique. L'édition ne les
  /// attend pas — c'est tout l'intérêt —, mais un test, lui, doit pouvoir.
  Future<void> get writes => history.settled;

  /// Les traits d'un même tracé : ceux qui partent de la même ancre, entre
  /// deux [SketchIntent.start] ou [SketchIntent.adopt].
  ///
  /// Un trait levé avant que l'écriture du précédent ait abouti ne sait pas
  /// encore quelle arête elle a choisie : il la retrouve par sa chaîne, au
  /// lieu de créer un calque de plus.
  Object _chain = Object();

  /// L'arête que la dernière écriture de chaque chaîne a choisie.
  final _chainTargets = Expando<SketchTarget>();

  /// Garde le tracé tel qu'il est maintenant. L'écriture part après les
  /// autres : si elle relisait l'état à ce moment-là, deux traits rapprochés
  /// n'en feraient qu'un, et Annuler les déferait ensemble.
  void _keep(SketchDraft? draft) {
    final chain = _chain;
    _after(() => _recording(() => _write(draft, chain)));
  }

  /// Fait [write], et en retient un pas de l'historique s'il a changé
  /// quelque chose sur l'appareil.
  Future<void> _recording(
    Future<void> Function() write, {
    LayerChange? along,
  }) async {
    final before = await layers.load();
    await write();
    final after = await layers.load();
    final step = SketchStep.between(before, after).along(along);
    if (step.isEmpty) return;
    _record(step);
  }

  /// Retient [step]. Les coutures de la gomme ne valent plus : les tracés ont
  /// changé.
  void _record(SketchStep step) {
    history.recordSketches(step);
    dispatch(const SketchSeamsGone());
  }

  /// Remet [step] sur l'appareil (ou le défait), puis reprend le tracé en
  /// mémoire là où cette photo le laisse. C'est ce qu'Annuler et Rétablir
  /// font d'un pas du crayon ou de la gomme (voir `TripHistory`).
  Future<void> replaySketch(SketchStep step, {required bool back}) async {
    await _put(step, back: back);
    final sketches = await layers.load();
    dispatch(SketchResumed(_resumedOn(sketches)));
  }

  /// Le tracé en mémoire, tel que [sketches] le gardent : relu de son arête,
  /// ou repartant de son ancre si elle n'y est plus.
  ///
  /// Repartant de son ancre, il garde sa cible : Rétablir la retrouvera. Le
  /// trait suivant, lui, l'écrira dans un tracé neuf (voir [writeSketch]).
  SketchDraft? _resumedOn(List<StoredSketch> sketches) {
    final draft = state.draft;
    final at = draft?.target;
    if (draft == null || at == null) return draft;
    final (sketch, edge) = _edgeOf(sketches, at);
    if (sketch == null || edge == null) {
      return SketchDraft(
        startAnchor: draft.startAnchor,
        opensAtAnchor: draft.opensAtAnchor,
      ).targetedAt(at);
    }
    return sketch.draftOf(edge, projector: projector);
  }

  /// Remet sur l'appareil les tracés que [step] a touchés, tels qu'il les a
  /// trouvés ([back]) ou laissés. Les autres ne sont pas réécrits.
  Future<void> _put(SketchStep step, {required bool back}) async {
    for (final change in step.changes) {
      final sketch = change.side(back: back);
      if (sketch == null) {
        layers.remove(change.side(back: !back)!.id);
      } else {
        layers.save(sketch);
      }
    }
  }

  void _forget(SketchTarget? at, Object chain) => _after(() async {
    final target = at ?? _chainTargets[chain];
    if (target != null) await _forgetting(target);
  });

  /// Les écritures se suivent, dans la file de l'historique : deux gestes
  /// rapprochés ne doivent pas se croiser, sans quoi la géométrie la plus
  /// ancienne peut arriver la dernière.
  void _after(Future<void> Function() work) => history.after(work);

  /// L'historique est oublié après coup aussi : un geste encore en cours
  /// d'écriture quand on a effacé y aurait laissé son pas.
  Future<void> _forgetting(SketchTarget at) async {
    await _dropping(at);
    // Les tracés ont changé hors du crayon et de la gomme : l'historique ne
    // peut plus y revenir.
    history.forget();
  }

  /// Retire le calque : sa ligne est sa seule arête.
  Future<void> _dropping(SketchTarget at) async {
    try {
      final (sketch, edge) = _edgeOf(await layers.load(), at);
      if (sketch == null || edge == null) return;
      layers.remove(sketch.id);
    } on Object catch (e, stack) {
      reportFailure('Tracé non supprimé', e, stack);
    }
  }

  Future<void> _write(SketchDraft? draft, Object chain) async {
    final target = draft?.target ?? _chainTargets[chain];
    // Un tracé sans segment ne se garde pas : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = target;
      if (at != null) {
        await _dropping(at);
      }
      return;
    }

    // Le service décide seul entre calque neuf et réécriture de l'arête : ici on ne fait que traduire ce que le tracé a en mémoire.
    final written = writeSketch(
      sketches: await layers.load(),
      newSketchId: await _freeSketchId(),
      write: DraftWrite(
        origin: _originOf(draft.startAnchor),
        points: [for (final p in draft.points) projector.toLatLng(p)],
        sources: [
          for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
        ],
        // Les vraies portions du tracé : chacune garde la mobilité dans
        // laquelle elle a été dessinée.
        mobilities: [
          for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
        ],
        opensAtAnchor: draft.opensAtAnchor,
        target: target,
      ),
    );

    layers.save(written.sketch);

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre. Un autre tracé, ouvert depuis,
    // n'a rien à en savoir.
    _chainTargets[chain] = written.at;
    if (identical(chain, _chain)) dispatch(SketchTargetedAt(written.at));
  }

  /// Remplace, dans l'arête telle que le disque la garde, la portion qui va
  /// du sommet [from] au sommet [to] par [points], dans la mobilité du
  /// calque.
  Future<void> _splicing(
    Id<StoredSketch> sketchId,
    Id<StoredEdge> edgeId, {
    required int from,
    required int to,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
  }) async {
    final (sketch, edge) = _edgeOf(await layers.load(), (
      sketchId: sketchId,
      edgeId: edgeId,
    ));
    if (sketch == null || edge == null) return;
    layers.save(
      sketch.withSplicedEdge(
        edge,
        from: from,
        to: to,
        points: points,
        sources: sources,
        mobilities: [StoredSpan(0, sketch.mobility)],
      ),
    );
  }

  /// L'ancre du tracé telle que le modèle la comprend.
  SketchOrigin _originOf(SketchAnchor anchor) {
    final point = projector.toLatLng(anchor.point);
    return switch (anchor) {
      StoredSketchAnchor(
        :final sketchId,
        spot: SketchNodeSpot(:final nodeId),
      ) =>
        NodeOrigin(sketchId: sketchId, nodeId: nodeId, point: point),
      _ => PointOrigin(point: point),
    };
  }

  /// Un id qu'aucun tracé gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freeSketchId() async {
    final base = 'sketch-$owner';
    final taken = {for (final p in await layers.load()) p.id.value};
    return Id<StoredSketch>(
      taken.contains(base)
          ? '$base-${DateTime.now().microsecondsSinceEpoch}'
          : base,
    );
  }

  /// Signale un échec d'écriture locale. Sans lui, il serait invisible : rien
  /// n'attend ces écritures, et elles ne rendent pas d'erreur.
  void reportFailure(String what, Object error, StackTrace stack);
}
