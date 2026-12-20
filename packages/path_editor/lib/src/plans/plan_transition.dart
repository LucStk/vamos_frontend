part of 'plan_editor.dart';

/// Ce qu'une transition peut lire hors de l'état, sans attendre : les plans
/// déjà lus, et le pont des coordonnées.
abstract interface class PlanReading {
  /// Les plans gardés, tels qu'ils ont déjà été lus. Vides tant que la
  /// lecture n'a pas abouti : ce qui s'en sert se décide dans le tour du
  /// geste, et ne peut pas l'attendre.
  List<StoredSketch> get keptPlans;

  /// Le pont entre les latitudes du disque et les offsets de la scène.
  SketchProjector get projector;
}

/// Ce qu'une action fait : l'état d'après, et ce qu'il reste à faire hors de
/// lui.
final class PlanTransition {
  const PlanTransition(
    this.next, {
    this.effects = const [],
    this.opens = false,
  });

  final PlanStore next;
  final List<PlanEffect> effects;

  /// Un tracé neuf commence, même s'il part de la même ancre : les écritures
  /// de l'ancien ne le concernent plus.
  final bool opens;
}

/// La machine des plans : ce que [action] fait de [state].
///
/// Pure : elle ne lit que [state] et [read], n'écrit rien, n'attend rien. Ce
/// qui doit toucher l'appareil sort dans [PlanTransition.effects].
///
/// Null quand l'action n'a pas de sens ici : une fusion de calques qui ne se
/// touchent pas, un lever de gomme sans coup de gomme. Une action acceptée
/// qui ne change rien rend [state] lui-même.
PlanTransition? planTransition(
  PlanStore state,
  PlanAction action,
  PlanReading read,
) {
  final toLatLng = read.projector.toLatLng;
  return switch (action) {
    // --- Le crayon ---------------------------------------------------------
    PlanStart(:final anchor, :final opensAtAnchor) => PlanTransition(
      state.startedAt(anchor, opensAtAnchor: opensAtAnchor),
      opens: true,
    ),
    PlanAdopt(:final draft) => _adopting(state, draft),
    PlanClear() => PlanTransition(
      state.cleared(),
      effects: [ForgetDraft(state.target)],
    ),
    PlanRelease() => _release(state, read),
    PlanContinue(:final planId, :final edgeId) => _continuing(
      state,
      read,
      planId,
      edgeId,
    ),
    PlanGrab(:final pointer) => PlanTransition(state.grabbedAt(pointer)),
    PlanExtend(:final pointer, :final endingAt) => PlanTransition(
      state.extended(pointer, endingAt: endingAt),
    ),
    PlanErase(:final count) => _kept(state, state.erased(count)),
    PlanSnap(:final sections) => _kept(state, state.snapped(sections)),
    PlanFail(:final failure) => PlanTransition(state.failing(failure)),
    PlanChooseMobility(:final type) => _choosing(state, type),
    PlanReopenIn(:final type) => _reopening(state, read, type),
    PlanSeedMobility(:final type) => PlanTransition(state.seeded(type)),
    PlanForgetInMemory() => PlanTransition(state.cleared()),
    PlanTargetedAt(:final at) => PlanTransition(state.targetedAt(at)),

    // --- Repasser sur un tracé gardé ---------------------------------------
    PlanStartOn(:final planId, :final edgeId, :final position) => switch (read
        .anchorAt(planId: planId, edgeId: edgeId, position: position)) {
      null => null,
      final anchor => PlanTransition(
        state.startedAt(anchor).leavingFrom(position),
        opens: true,
      ),
    },
    PlanAlong(:final pointer, :final position) => PlanTransition(
      state.extended(pointer).alongTrail(position),
    ),
    PlanOff(:final pointer) => PlanTransition(
      state.extended(pointer).offTrail(),
    ),
    PlanReleaseOn(:final edgeId, :final position, :final planId) => _releaseOn(
      state,
      read,
      edgeId,
      position,
      planId,
    ),

    // --- Les lignes --------------------------------------------------------
    PlanDrawLine(:final from, :final joints, :final end) => switch ([
      for (final p in joints) toLatLng(p),
      if (end != null) toLatLng(end),
    ]) {
      [] => null,
      final points => _writing(
        state,
        WriteDrawnLine(
          start: toLatLng(from),
          points: points,
          mobility: state.mobility,
        ),
      ),
    },
    PlanStartLine(:final id, :final a, :final b) => _writing(
      state,
      WriteLine(id, [toLatLng(a), toLatLng(b)], state.mobility),
    ),
    PlanMoveLinePoint(:final id, :final index, :final point) => _writing(
      state,
      WriteLineEdit(id, MovePoint(index, toLatLng(point))),
    ),
    PlanInsertLinePoint(:final id, :final index, :final point) => _writing(
      state,
      WriteLineEdit(id, InsertPoint(index, toLatLng(point))),
    ),
    PlanRemoveLinePoint(:final id, :final index) => _writing(
      state,
      WriteLineEdit(id, RemovePoint(index)),
    ),
    PlanJoinLines(:final id, :final index, :final onto, :final ontoIndex) =>
      _writing(state, WriteJoin(id, index, onto, ontoIndex)),
    PlanComputeLine() => _writing(state, WriteComputed(action, state.mobility)),

    // --- Les calques -------------------------------------------------------
    PlanDrop(:final planIds, :final along) =>
      planIds.isEmpty
          ? null
          : PlanTransition(
              planIds.contains(state.target?.planId) ? state.cleared() : state,
              effects: [RecordWrite(WriteRemoval(planIds), along: along)],
            ),
    PlanMergeAll(:final planIds) =>
      planIds.length < 2 || mergedAll(_plansIn(read.keptPlans, planIds)) == null
          ? null
          : PlanTransition(
              planIds.skip(1).contains(state.target?.planId)
                  ? state.cleared()
                  : state,
              effects: [RecordWrite(WriteMergeAll(planIds))],
            ),
    PlanMergeInto(:final source, :final target) => _mergingInto(
      state,
      read,
      source,
      target,
    ),
    PlanRouteMoved() => PlanTransition(
      state,
      effects: const [PlansMovedElsewhere()],
    ),

    // --- La gomme ----------------------------------------------------------
    PlanRubThrough(:final points, :final radius) => PlanTransition(
      state.rubbing(_rubbedThrough(state, read, points, radius)),
    ),
    PlanEndRub() => switch (state.rub) {
      final rub? when rub.last != null => PlanTransition(
        state.rubbing(rub.lifted()),
        effects: [if (rub.changed) CommitRub(rub)],
      ),
      _ => null,
    },
    PlanCancelRub() => switch (state.rub) {
      final rub? when rub.last != null => PlanTransition(
        state.rubbing(PlanRub.over(rub.before, read.projector.toWorld)),
      ),
      _ => null,
    },
    PlanForgetRub() => PlanTransition(state.rubbing(null)),
    PlanSnapSeams(:final matched) => _snappingSeams(state, matched),
    PlanSeamsLeft(:final seams) => PlanTransition(state.withSeams(seams)),
    PlanSeamsGone() =>
      state.seams.isEmpty ? null : PlanTransition(state.withSeams(const [])),
    PlanResumed(:final draft) => PlanTransition(state.resumed(draft)),
  };
}

/// Ce qui est tracé mérite le disque, s'il a changé.
PlanTransition _kept(PlanStore state, PlanStore next) => identical(next, state)
    ? PlanTransition(state)
    : PlanTransition(next, effects: [KeepDraft(next.draft)]);

/// Une écriture à ranger dans l'historique, sans rien changer au tracé.
PlanTransition _writing(PlanStore state, PlanWrite write) =>
    PlanTransition(state, effects: [RecordWrite(write)]);

PlanTransition _adopting(PlanStore state, SketchDraft draft) =>
    PlanTransition(state.adopted(draft), opens: true);

PlanTransition _release(PlanStore state, PlanReading read) {
  final on = state.trail;
  if (on != null && on.count > 0) return _releaseOffPlan(state, read, on);
  final released = state.released();
  return identical(released, state)
      ? PlanTransition(state.withoutTrail())
      : PlanTransition(
          released.withoutTrail(),
          effects: [KeepDraft(released.draft)],
        );
}

/// Le trait parti d'une arête gardée se lève ailleurs : c'est une branche,
/// greffée là où le doigt a quitté l'arête. Ce qu'il a suivi sur elle avant
/// de la quitter ne compte pas.
///
/// Rien si le doigt ne l'a jamais quittée.
PlanTransition _releaseOffPlan(
  PlanStore state,
  PlanReading read,
  PlanTrail on,
) {
  final drawn = state.released().draft;
  final start = drawn?.startAnchor;
  final spot = start is PlanSketchAnchor ? start.spot : null;
  final rest = drawn == null || on.count >= drawn.points.length
      ? const <WorldOffset>[]
      : drawn.points.sublist(on.count);
  final anchor = start is PlanSketchAnchor && spot is PlanVertexSpot
      ? read.anchorAt(
          planId: start.planId,
          edgeId: spot.edgeId,
          position: on.position,
        )
      : null;
  if (!on.left || rest.isEmpty || anchor == null) {
    return PlanTransition(state.cleared());
  }
  return _kept(state, state.startedAt(anchor).appended(rest));
}

/// Rien si le crayon est déjà posé au bout de l'arête pour ouvrir un calque
/// neuf dans une autre mobilité (voir [_reopening]) : le saisir ne doit pas
/// rouvrir le calque qu'on vient de fermer, dans son ancienne mobilité.
/// Revenu à la sienne, on le prolonge.
PlanTransition? _continuing(
  PlanStore state,
  PlanReading read,
  Id<StoredSketch> planId,
  Id<StoredEdge> edgeId,
) {
  final (plan, edge) = _edgeOf(read.keptPlans, (
    planId: planId,
    edgeId: edgeId,
  ));
  if (plan == null || edge == null) return null;
  if (state.draft
      case SketchDraft(
        target: null,
        points: [],
        startAnchor: PlanSketchAnchor(
          planId: final at,
          spot: PlanVertexSpot(edgeId: final on, :final vertex),
        ),
      )
      when at == planId &&
          on == edgeId &&
          vertex == plan.lineOf(edge).length - 1 &&
          state.mobility != edge.mobilities.lastOrNull?.value) {
    return PlanTransition(state);
  }
  return _adopting(state, plan.draftOf(edge, projector: read.projector));
}

/// Un trait parti de cette même arête redessine la portion qui va de son
/// départ jusqu'ici : elle est remplacée par ce qui vient d'être dessiné,
/// dans un sens ou dans l'autre, et le tracé en mémoire s'arrête là.
PlanTransition _releaseOn(
  PlanStore state,
  PlanReading read,
  Id<StoredEdge> edgeId,
  double position,
  Id<StoredSketch>? planId,
) {
  final released = state.released();
  final drawn = released.draft;
  final start = drawn?.startAnchor;
  if (drawn == null ||
      drawn.target != null ||
      !drawn.hasSegment ||
      start is! PlanSketchAnchor) {
    return _release(state, read);
  }
  final spot = start.spot;
  final (_, edge) = _edgeOf(read.keptPlans, (
    planId: start.planId,
    edgeId: edgeId,
  ));
  if (spot is! PlanVertexSpot ||
      edge == null ||
      spot.edgeId != edgeId ||
      (planId != null && planId != start.planId)) {
    return _release(state, read);
  }
  final end = position.round().clamp(0, edge.pointCount - 1);
  if (end == spot.vertex) return _release(state, read);

  // Dessiné à rebours de l'arête : on retourne le trait, l'arête garde son
  // sens. Un seul geste, donc une seule provenance ; la mobilité reste celle
  // du calque.
  final forward = spot.vertex < end;
  final points = [for (final p in drawn.points) read.projector.toLatLng(p)];
  final sources = [
    for (final s in drawn.sources) StoredSpan(s.startIndex, s.value),
  ];
  return PlanTransition(
    released.cleared(),
    effects: [
      RecordWrite(
        WriteSplice(
          start.planId,
          edgeId,
          from: forward ? spot.vertex : end,
          to: forward ? end : spot.vertex,
          points: forward ? points : points.reversed.toList(),
          sources: forward ? sources : [StoredSpan(0, sources.last.value)],
        ),
      ),
    ],
  );
}

/// Un calque n'a qu'une mobilité : changer de mobilité au milieu d'un tracé
/// déjà gardé le ferme, et la suite part dans un calque neuf, accroché à son
/// bout ([_reopening]), une fois les écritures en cours passées : la cible du
/// tracé en vient.
PlanTransition _choosing(PlanStore state, MobilityType type) {
  final draft = state.draft;
  if (draft == null || !draft.hasSegment || draft.lastRun.mobility == type) {
    return PlanTransition(state.choosing(type));
  }
  return PlanTransition(state, effects: [AfterWrites(PlanReopenIn(type))]);
}

PlanTransition _reopening(
  PlanStore state,
  PlanReading read,
  MobilityType type,
) {
  final at = state.draft?.target;
  final end = at == null
      ? null
      : read.anchorAt(planId: at.planId, edgeId: at.edgeId, position: 1e9);
  return PlanTransition(
    end == null
        ? state.choosing(type)
        : state.cleared().startedAt(end).choosing(type),
  );
}

PlanTransition? _mergingInto(
  PlanStore state,
  PlanReading read,
  Id<StoredSketch> source,
  Id<StoredSketch> target,
) {
  final from = _planOf(read.keptPlans, source);
  final into = _planOf(read.keptPlans, target);
  if (from == null || into == null || source == target) return null;
  if (mergedInto(into, from) == null) return null;
  return PlanTransition(
    state.target?.planId == source ? state.cleared() : state,
    effects: [RecordWrite(WriteMergeInto(source, target))],
  );
}

/// Le premier point d'un geste le commence, sur les plans tels que la carte
/// les montre.
PlanRub _rubbedThrough(
  PlanStore state,
  PlanReading read,
  List<WorldOffset> points,
  double radius,
) {
  final current = state.rub;
  var rub = current != null && current.last != null
      ? current
      : PlanRub.over(current?.shown ?? read.keptPlans, read.projector.toWorld);
  for (final p in points) {
    rub = rub.rubbedTo(p, radius: radius);
  }
  return rub;
}

/// Les segments d'une même arête se recousent du dernier au premier : les
/// sommets d'avant ne bougent pas.
PlanTransition? _snappingSeams(
  PlanStore state,
  List<(RubSeam, List<LatLng>)> matched,
) {
  final todo = [
    for (final (seam, points) in matched)
      if (points.isNotEmpty) (seam, points),
  ]..sort((a, b) => b.$1.vertex.compareTo(a.$1.vertex));
  if (todo.isEmpty) return null;
  return PlanTransition(
    state.withSeams(const []),
    effects: [RecordWrite(WriteSeams(todo))],
  );
}

extension PlanReadingAnchors on PlanReading {
  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche. Null si l'arête n'est plus là.
  ///
  /// Un sommet, et non le point exact du doigt : les deux pistes d'une arête
  /// sont indexés par sommet, et fourcher entre deux obligerait à les
  /// ré-interpoler.
  PlanSketchAnchor? anchorAt({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) {
    final (plan, edge) = _edgeOf(keptPlans, (planId: planId, edgeId: edgeId));
    if (plan == null || edge == null) return null;

    final line = plan.lineOf(edge);
    final vertex = position.round().clamp(0, line.length - 1);
    return PlanSketchAnchor(
      planId: planId,
      spot: PlanVertexSpot(edgeId: edgeId, vertex: vertex),
      point: projector.toWorld(line[vertex]),
    );
  }
}

/// Les calques [planIds] de [plans], dans cet ordre ; null s'il en manque.
List<StoredSketch>? _plansIn(
  List<StoredSketch> plans,
  List<Id<StoredSketch>> planIds,
) {
  final byId = {for (final p in plans) p.id: p};
  final found = [for (final id in planIds) ?byId[id]];
  return found.length == planIds.length ? found : null;
}

StoredSketch? _planOf(List<StoredSketch> plans, Id<StoredSketch> planId) =>
    plans.where((p) => p.id == planId).firstOrNull;

/// Le plan et l'arête que [at] désigne, s'ils sont toujours là.
(StoredSketch?, StoredEdge?) _edgeOf(
  List<StoredSketch> plans,
  SketchTarget at,
) {
  final plan = _planOf(plans, at.planId);
  final edge = plan?.edges.where((e) => e.id == at.edgeId).firstOrNull;
  return (plan, edge);
}
