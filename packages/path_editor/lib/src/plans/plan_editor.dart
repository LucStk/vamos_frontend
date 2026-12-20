import 'dart:async';

import 'package:latlong2/latlong.dart';

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/plans/sketch_projector.dart';
import 'package:path_editor/src/plans/stored_sketches_repository.dart';
import 'package:path_editor/src/domain/routing_failure.dart';
import 'package:path_editor/src/plans/plan_step.dart';
import 'package:path_editor/src/plans/plan_merge.dart';
import 'package:path_editor/src/plans/plan_restore.dart';
import 'package:path_editor/src/plans/plan_rub.dart';
import 'package:path_editor/src/plans/plan_store.dart';
import 'package:path_editor/src/plans/sketch_action.dart';
import 'package:path_editor/src/plans/sketch_anchor.dart';
import 'package:path_editor/src/plans/sketch_draft.dart';
import 'package:path_editor/src/plans/sketch_write.dart';
import 'package:path_editor/src/domain/geometry_source.dart';
import 'package:path_editor/src/domain/mobility_type.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';
import 'package:path_editor/src/layers/layer_editor.dart';

part 'plan_action.dart';
part 'plan_effect.dart';
part 'plan_transition.dart';

/// L'édition des plans d'un propriétaire [K] (un voyage, pour l'app) : le
/// tracé en cours, et ceux qui sont gardés.
///
/// Une machine d'états, sur le modèle de `ModeMachine` (map_engine) : les
/// gestes lui envoient des [PlanAction] par [dispatch], [planTransition] en
/// tire l'état d'après ([PlanStore]) et les effets à lancer ([PlanEffect]),
/// et l'éditeur pose l'état puis exécute les effets dans la file de
/// l'historique. Tout ce qui se décide est dans la transition, pure ; ici il
/// ne reste que l'exécution.
///
/// Un mixin que l'application monte sur un provider en lui fournissant ses
/// dépendances. Il ne passe pas par la file de mutations : les plans ne sont
/// pas la route, et leur dépôt ordonne ses écritures.
///
/// Les gestes lui parlent par intentions — `.release()`, `.erase(n)` — et non
/// en lui passant un tracé : lui seul sait ce qu'il tient, et lui seul décide
/// ce qui mérite le disque. C'est aussi pourquoi [dispatch] est synchrone :
/// un trait doit suivre le doigt pendant qu'un itinéraire se calcule.
mixin PlanEditor<K> implements StateWriter<PlanStore>, PlanReading {
  /// À qui sont les plans.
  K get owner;

  /// Les plans gardés.
  StoredSketchesRepository<K> get plansRepo;

  /// L'appareil a changé : ce qui lit les plans gardés doit les relire.
  void plansChanged();

  /// L'historique : le crayon et la gomme y rangent leurs pas, et leurs
  /// écritures passent par sa file.
  PlanRecorder get history;

  // --- La machine ---------------------------------------------------------

  /// Envoie [action] : l'état change dans ce tour-ci, les écritures suivent
  /// dans la file de l'historique. Faux si l'action a été refusée (voir
  /// [planTransition]) : rien n'a alors changé.
  bool dispatch(PlanAction action) {
    final t = planTransition(state, action, this);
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
    final action = PlanComputeLine(points);
    dispatch(action);
    return action.result;
  }

  /// Pose l'état d'après. Une action qui n'a rien changé rend l'état tel
  /// quel : il n'y a alors rien à redessiner.
  void _commit(PlanTransition t) {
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
  void _run(PlanEffect effect, Object before) => switch (effect) {
    KeepDraft(:final draft) => _keep(draft),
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
      final step = PlanStep.between(rub.before, rub.shown);
      await _put(step, back: false);
      history.recordPlans(step);
      dispatch(PlanSeamsLeft(seamsBetween(rub.before, rub.shown)));
      plansChanged();
    }),
    AfterWrites(:final action) => _after(() async => dispatch(action)),
    PlansMovedElsewhere() => () {
      plansRepo.forget(owner);
      _changedElsewhere();
    }(),
  };

  /// Fait [write] sur les plans tels que l'appareil les a maintenant.
  Future<void> _execute(PlanWrite write) async {
    switch (write) {
      case WriteDrawnLine(:final start, :final points, :final mobility):
        await plansRepo.save(
          owner,
          StoredSketch.singleEdge(
            id: await _freePlanId(),
            points: points,
            sources: const [StoredSpan(0, GeometrySource.drawn)],
            mobilities: [StoredSpan(0, mobility)],
            startPoint: start,
            updatedAt: DateTime.now(),
          ),
        );
        plansChanged();
      case WriteLine(:final id, :final points, :final mobility):
        await plansRepo.save(owner, _line(id, points, mobility));
        plansChanged();
      case WriteLineEdit(:final id, :final edit):
        await _reshapeLine(id, edit);
      case WriteJoin(:final id, :final index, :final onto, :final ontoIndex):
        await _joinLines(id, index, onto, ontoIndex);
      case WriteSplice(
        :final planId,
        :final edgeId,
        :final from,
        :final to,
        :final points,
        :final sources,
      ):
        await _splicing(
          planId,
          edgeId,
          from: from,
          to: to,
          points: points,
          sources: sources,
        );
      case WriteRemoval(:final planIds):
        for (final id in planIds) {
          await plansRepo.remove(owner, id);
        }
        plansChanged();
      case WriteMergeAll(:final planIds):
        final merged = mergedAll(
          _plansIn(await plansRepo.load(owner), planIds),
        );
        if (merged == null) return;
        await plansRepo.save(owner, merged);
        for (final id in planIds.skip(1)) {
          await plansRepo.remove(owner, id);
        }
        plansChanged();
      case WriteMergeInto(:final source, :final target):
        final now = {for (final p in await plansRepo.load(owner)) p.id: p};
        final merged = switch ((now[target], now[source])) {
          (final t?, final s?) => mergedInto(t, s),
          _ => null,
        };
        if (merged == null) return;
        await plansRepo.save(owner, merged);
        await plansRepo.remove(owner, source);
        plansChanged();
      case WriteSeams(:final matched):
        await _snapSeams(matched);
      case WriteComputed(:final action, :final mobility):
        try {
          action._done.complete(
            await plansRepo.compute(
              owner,
              planId: await _freePlanId(),
              points: action.points,
              mobility: mobility,
            ),
          );
          plansChanged();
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
    final plans = await plansRepo.load(owner);
    final plan = _planOf(plans, id);
    final other = _planOf(plans, onto);
    if (plan == null || other == null || id == onto) return;
    if (plan.edges.length != 1 || other.edges.length != 1) return;
    final line = plan.line;
    final otherLine = other.line;
    if (index != 0 && index != line.length - 1) return;
    if (ontoIndex != 0 && ontoIndex != otherLine.length - 1) return;
    final at = otherLine[ontoIndex];

    if (plan.mobility != other.mobility) {
      await plansRepo.save(
        owner,
        _line(id, [...line]..[index] = at, plan.mobility, title: plan.title),
      );
      plansChanged();
      return;
    }
    // Le bout lâché finit la ligne, et l'autre ligne part du bout touché.
    final head = index == 0 ? line.reversed.toList() : line;
    final tail = ontoIndex == 0 ? otherLine : otherLine.reversed.toList();
    final joined = [...head.sublist(0, head.length - 1), ...tail];
    await plansRepo.save(
      owner,
      _line(id, joined, plan.mobility, title: plan.title),
    );
    await plansRepo.remove(owner, onto);
    plansChanged();
  }

  Future<void> _reshapeLine(Id<StoredSketch> id, LineEdit edit) async {
    final plan = _planOf(await plansRepo.load(owner), id);
    if (plan == null || plan.edges.length != 1) return;
    final List<LatLng> changed;
    try {
      changed = edit.applyTo(plan.line);
    } on RangeError {
      return;
    }
    if (changed.length < 2) {
      await plansRepo.remove(owner, id);
    } else {
      await plansRepo.save(
        owner,
        _line(id, changed, plan.mobility, title: plan.title),
      );
    }
    plansChanged();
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
    final plans = {for (final p in await plansRepo.load(owner)) p.id: p};
    final touched = <Id<StoredSketch>>{};
    for (final (seam, points) in todo) {
      final plan = plans[seam.planId];
      final edge = plan?.edges.where((e) => e.id == seam.edgeId).firstOrNull;
      if (plan == null || edge == null) continue;
      if (seam.vertex + 1 > edge.pointCount - 1) continue;
      plans[plan.id] = plan.withSplicedEdge(
        edge,
        from: seam.vertex,
        to: seam.vertex + 1,
        points: points,
        sources: const [StoredSpan(0, GeometrySource.matched)],
        mobilities: [StoredSpan(0, seam.mobility)],
      );
      touched.add(plan.id);
    }
    for (final id in touched) {
      await plansRepo.save(owner, plans[id]!);
    }
    if (touched.isNotEmpty) plansChanged();
  }

  // --- Les plans gardés ----------------------------------------------------

  /// Le tracé de l'arête [edgeId], prêt à être adopté. Null si elle n'est
  /// plus là.
  ///
  /// Il repart du premier bout de la ligne.
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId,
  ) async {
    final (plan, edge) = _edgeOf(await plansRepo.load(owner), (
      planId: planId,
      edgeId: edgeId,
    ));
    if (plan == null || edge == null) return null;
    return plan.draftOf(edge, projector: projector);
  }

  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche (voir [PlanReadingAnchors.anchorAt]).
  /// Lu dans le tour du geste, donc sur les plans déjà lus ([keptPlans]).
  PlanSketchAnchor? planAnchorAt({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) => anchorAt(planId: planId, edgeId: edgeId, position: position);

  // --- Poser l'état, puis écrire -------------------------------------------

  /// Les écritures en cours, dans la file de l'historique. L'édition ne les
  /// attend pas — c'est tout l'intérêt —, mais un test, lui, doit pouvoir.
  Future<void> get writes => history.settled;

  /// Les traits d'un même tracé : ceux qui partent de la même ancre, entre
  /// deux [PlanAction.start] ou [PlanAction.adopt].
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

  /// Les plans ont changé hors du crayon et de la gomme : ce qui les lit doit
  /// les relire, et l'historique ne peut plus y revenir.
  void _changedElsewhere() {
    plansChanged();
    history.forget();
  }

  /// Fait [write], et en retient un pas de l'historique s'il a changé
  /// quelque chose sur l'appareil.
  Future<void> _recording(
    Future<void> Function() write, {
    LayerChange? along,
  }) async {
    final before = await plansRepo.load(owner);
    await write();
    final after = await plansRepo.load(owner);
    final step = PlanStep.between(before, after).along(along);
    if (step.isEmpty) return;
    _record(step);
  }

  /// Retient [step]. Les coutures de la gomme ne valent plus : les plans ont
  /// changé.
  void _record(PlanStep step) {
    history.recordPlans(step);
    dispatch(const PlanSeamsGone());
  }

  /// Remet [step] sur l'appareil (ou le défait), puis reprend le tracé en
  /// mémoire là où cette photo le laisse. C'est ce qu'Annuler et Rétablir
  /// font d'un pas du crayon ou de la gomme (voir `TripHistory`).
  Future<void> replayPlan(PlanStep step, {required bool back}) async {
    await _put(step, back: back);
    final plans = await plansRepo.load(owner);
    dispatch(PlanResumed(_resumedOn(plans)));
    plansChanged();
  }

  /// Le tracé en mémoire, tel que [plans] le gardent : relu de son arête,
  /// ou repartant de son ancre si elle n'y est plus.
  ///
  /// Repartant de son ancre, il garde sa cible : Rétablir la retrouvera. Le
  /// trait suivant, lui, l'écrira dans un plan neuf (voir [writeSketch]).
  SketchDraft? _resumedOn(List<StoredSketch> plans) {
    final draft = state.draft;
    final at = draft?.target;
    if (draft == null || at == null) return draft;
    final (plan, edge) = _edgeOf(plans, at);
    if (plan == null || edge == null) {
      return SketchDraft(
        startAnchor: draft.startAnchor,
        opensAtAnchor: draft.opensAtAnchor,
      ).targetedAt(at);
    }
    return plan.draftOf(edge, projector: projector);
  }

  /// Remet sur l'appareil les plans que [step] a touchés, tels qu'il les a
  /// trouvés ([back]) ou laissés. Les autres ne sont pas réécrits.
  Future<void> _put(PlanStep step, {required bool back}) async {
    for (final change in step.changes) {
      final plan = change.side(back: back);
      if (plan == null) {
        await plansRepo.remove(owner, change.side(back: !back)!.id);
      } else {
        await plansRepo.save(owner, plan);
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
    _changedElsewhere();
  }

  /// Retire le calque : sa ligne est sa seule arête.
  Future<void> _dropping(SketchTarget at) async {
    try {
      final (plan, edge) = _edgeOf(await plansRepo.load(owner), at);
      if (plan == null || edge == null) return;
      await plansRepo.remove(owner, plan.id);
    } on Object catch (e, stack) {
      reportFailure('Tracé non supprimé', e, stack);
    }
  }

  Future<void> _write(SketchDraft? draft, Object chain) async {
    final target = draft?.target ?? _chainTargets[chain];
    // Un tracé sans segment n'est pas un plan : ce qui était gardé est oublié.
    if (draft == null || !draft.hasSegment) {
      final at = target;
      if (at != null) {
        await _dropping(at);
        plansChanged();
      }
      return;
    }

    // Le service décide seul entre calque neuf et réécriture de l'arête : ici on ne fait que traduire ce que le tracé a en mémoire.
    final written = writeSketch(
      plans: await plansRepo.load(owner),
      newPlanId: await _freePlanId(),
      write: SketchWrite(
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

    await plansRepo.save(owner, written.plan);
    plansChanged();

    // Le tracé retient l'arête que l'écriture a choisie : le geste suivant la
    // retrouve au lieu d'en créer une autre. Un autre tracé, ouvert depuis,
    // n'a rien à en savoir.
    _chainTargets[chain] = written.at;
    if (identical(chain, _chain)) dispatch(PlanTargetedAt(written.at));
  }

  /// Remplace, dans l'arête telle que le disque la garde, la portion qui va
  /// du sommet [from] au sommet [to] par [points], dans la mobilité du
  /// calque.
  Future<void> _splicing(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId, {
    required int from,
    required int to,
    required List<LatLng> points,
    required List<StoredSpan<GeometrySource>> sources,
  }) async {
    final (plan, edge) = _edgeOf(await plansRepo.load(owner), (
      planId: planId,
      edgeId: edgeId,
    ));
    if (plan == null || edge == null) return;
    await plansRepo.save(
      owner,
      plan.withSplicedEdge(
        edge,
        from: from,
        to: to,
        points: points,
        sources: sources,
        mobilities: [StoredSpan(0, plan.mobility)],
      ),
    );
    plansChanged();
  }

  /// L'ancre du tracé telle que le modèle la comprend.
  SketchOrigin _originOf(SketchAnchor anchor) {
    final point = projector.toLatLng(anchor.point);
    return switch (anchor) {
      PlanSketchAnchor(:final planId, spot: PlanNodeSpot(:final nodeId)) =>
        NodeOrigin(planId: planId, nodeId: nodeId, point: point),
      _ => PointOrigin(point: point),
    };
  }

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId() async {
    final base = 'sketch-$owner';
    final taken = {for (final p in await plansRepo.load(owner)) p.id.value};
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
