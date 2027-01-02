part of 'sketch_editor.dart';

/// Ce qu'une transition peut lire hors de l'état, sans attendre : les tracés
/// déjà lus, et le pont des coordonnées.
abstract interface class SketchReading {
  /// Les tracés gardés, tels qu'ils ont déjà été lus. Vides tant que la
  /// lecture n'a pas abouti : ce qui s'en sert se décide dans le tour du
  /// geste, et ne peut pas l'attendre.
  List<StoredSketch> get keptSketches;

  /// Le pont entre les latitudes du disque et les offsets de la scène.
  SketchProjector get projector;
}

/// Ce qu'une action fait : l'état d'après, et ce qu'il reste à faire hors de
/// lui.
final class SketchTransition {
  const SketchTransition(
    this.next, {
    this.effects = const [],
    this.opens = false,
  });

  final SketchEditorState next;
  final List<SketchEffect> effects;

  /// Un tracé neuf commence, même s'il part de la même ancre : les écritures
  /// de l'ancien ne le concernent plus.
  final bool opens;
}

/// La machine des tracés : ce que [action] fait de [state].
///
/// Pure : elle ne lit que [state] et [read], n'écrit rien, n'attend rien. Ce
/// qui doit toucher l'appareil sort dans [SketchTransition.effects].
///
/// Null quand l'action n'a pas de sens ici : une fusion de calques qui ne se
/// touchent pas, un lever de gomme sans coup de gomme. Une action acceptée
/// qui ne change rien rend [state] lui-même.
SketchTransition? sketchTransition(
  SketchEditorState state,
  SketchIntent action,
  SketchReading read,
) {
  final toLatLng = read.projector.toLatLng;
  return switch (action) {
    // --- Le crayon ---------------------------------------------------------
    SketchStart(:final anchor, :final opensAtAnchor) => SketchTransition(
      state.startedAt(anchor, opensAtAnchor: opensAtAnchor),
      opens: true,
    ),
    SketchAdopt(:final draft) => _adopting(state, draft),
    SketchClear() => SketchTransition(
      state.cleared(),
      effects: [ForgetDraft(state.target)],
    ),
    SketchRelease() => _release(state, read),
    SketchContinue(:final sketchId, :final edgeId) => _continuing(
      state,
      read,
      sketchId,
      edgeId,
    ),
    SketchGrab(:final pointer) => SketchTransition(state.grabbedAt(pointer)),
    SketchExtend(:final pointer, :final endingAt) => SketchTransition(
      state.extended(pointer, endingAt: endingAt),
    ),
    SketchErase(:final count) => _kept(state, state.erased(count)),
    SketchSnap(:final stroke, :final sections) => _snapping(
      state,
      stroke,
      sections,
    ),
    SketchReanchor(:final at) => _reanchoring(state, read, at),
    SketchFail(:final failure) => SketchTransition(state.failing(failure)),
    SketchChooseMobility(:final type) => _choosing(state, type),
    SketchReopenIn(:final type) => _reopening(state, read, type),
    SketchSeedMobility(:final type) => SketchTransition(state.seeded(type)),
    SketchForgetInMemory() => SketchTransition(state.cleared()),
    SketchTargetedAt(:final at) => SketchTransition(state.targetedAt(at)),

    // --- Repasser sur un tracé gardé ---------------------------------------
    SketchStartOn(:final sketchId, :final edgeId, :final position) =>
      switch (read.anchorAt(
        sketchId: sketchId,
        edgeId: edgeId,
        position: position,
      )) {
        null => null,
        final anchor => SketchTransition(
          state.startedAt(anchor).leavingFrom(position),
          opens: true,
        ),
      },
    SketchAlong(:final pointer, :final position) => SketchTransition(
      state.extended(pointer).alongTrail(position),
    ),
    SketchOff(:final pointer) => SketchTransition(
      state.extended(pointer).offTrail(),
    ),
    SketchReleaseOn(:final edgeId, :final position, :final sketchId) =>
      _releaseOn(state, read, edgeId, position, sketchId),

    // --- Les lignes --------------------------------------------------------
    SketchDrawLine(:final from, :final joints, :final end) => switch ([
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
    SketchStartLine(:final id, :final a, :final b) => _writing(
      state,
      WriteLine(id, [toLatLng(a), toLatLng(b)], state.mobility),
    ),
    SketchMoveLinePoint(:final id, :final index, :final point) => _writing(
      state,
      WriteLineEdit(id, MovePoint(index, toLatLng(point))),
    ),
    SketchInsertLinePoint(:final id, :final index, :final point) => _writing(
      state,
      WriteLineEdit(id, InsertPoint(index, toLatLng(point))),
    ),
    SketchRemoveLinePoint(:final id, :final index) => _writing(
      state,
      WriteLineEdit(id, RemovePoint(index)),
    ),
    SketchJoinLines(:final id, :final index, :final onto, :final ontoIndex) =>
      _writing(state, WriteJoin(id, index, onto, ontoIndex)),
    SketchComputeLine() => _writing(
      state,
      WriteComputed(action, state.mobility),
    ),

    // --- Les calques -------------------------------------------------------
    SketchDrop(:final sketchIds, :final along) =>
      sketchIds.isEmpty
          ? null
          : SketchTransition(
              sketchIds.contains(state.target?.sketchId)
                  ? state.cleared()
                  : state,
              effects: [RecordWrite(WriteRemoval(sketchIds), along: along)],
            ),
    SketchMergeAll(:final sketchIds) =>
      sketchIds.length < 2 ||
              mergedAll(_sketchesIn(read.keptSketches, sketchIds)) == null
          ? null
          : SketchTransition(
              sketchIds.skip(1).contains(state.target?.sketchId)
                  ? state.cleared()
                  : state,
              effects: [RecordWrite(WriteMergeAll(sketchIds))],
            ),
    SketchMergeInto(:final source, :final target) => _mergingInto(
      state,
      read,
      source,
      target,
    ),
    SketchRouteMoved() => SketchTransition(
      state,
      effects: const [SketchesMovedElsewhere()],
    ),

    // --- La gomme ----------------------------------------------------------
    SketchRubThrough(:final points, :final radius) => SketchTransition(
      state.rubbing(_rubbedThrough(state, read, points, radius)),
    ),
    SketchEndRub() => switch (state.rub) {
      final rub? when rub.last != null => SketchTransition(
        state.rubbing(rub.lifted()),
        effects: [if (rub.changed) CommitRub(rub)],
      ),
      _ => null,
    },
    SketchCancelRub() => switch (state.rub) {
      final rub? when rub.last != null => SketchTransition(
        state.rubbing(SketchRub.over(rub.before, read.projector.toWorld)),
      ),
      _ => null,
    },
    SketchForgetRub() => SketchTransition(state.rubbing(null)),
    SketchSnapSeams(:final matched) => _snappingSeams(state, matched),
    SketchSeamsLeft(:final seams) => SketchTransition(state.withSeams(seams)),
    SketchSeamsGone() =>
      state.seams.isEmpty ? null : SketchTransition(state.withSeams(const [])),
    SketchResumed(:final draft) => SketchTransition(state.resumed(draft)),
  };
}

/// Ce qui est tracé mérite le disque, s'il a changé.
SketchTransition _kept(SketchEditorState state, SketchEditorState next) =>
    identical(next, state)
    ? SketchTransition(state)
    : SketchTransition(next, effects: [KeepDraft(next.draft)]);

/// Une écriture à ranger dans l'historique, sans rien changer au tracé.
SketchTransition _writing(SketchEditorState state, SketchWrite write) =>
    SketchTransition(state, effects: [RecordWrite(write)]);

SketchTransition _adopting(SketchEditorState state, SketchDraft draft) =>
    SketchTransition(state.adopted(draft), opens: true);

SketchTransition _release(SketchEditorState state, SketchReading read) {
  final on = state.trail;
  if (on != null && on.count > 0) return _releaseOffSketch(state, read, on);
  final released = state.released();
  return identical(released, state)
      ? SketchTransition(state.withoutTrail())
      : SketchTransition(
          released.withoutTrail(),
          effects: [
            KeepDraft(released.draft),
            if (state.draft?.drawnStroke case final stroke?)
              StrokeDrawn(stroke),
          ],
        );
}

/// Le trait est recalé dans le tracé en mémoire s'il y est : c'est lui que les
/// prochaines écritures garderont. Sinon, dans les tracés gardés.
///
/// Rien pendant un geste : il retient des sommets, que le recalage décale.
SketchTransition? _snapping(
  SketchEditorState state,
  DrawnStroke stroke,
  List<SketchSection> sections,
) {
  if (state.trail != null || (state.draft?.stroke.isNotEmpty ?? false)) {
    return null;
  }
  final snapped = state.draft?.snapped(stroke, sections);
  return snapped == null
      ? _writing(state, WriteSnap(stroke, sections))
      : SketchTransition(state.resumed(snapped), effects: [KeepDraft(snapped)]);
}

/// Le crayon attend au bord d'une arête qui vient de bouger : il se repose au
/// sommet le plus proche de là où il était.
SketchTransition? _reanchoring(
  SketchEditorState state,
  SketchReading read,
  SketchTarget at,
) {
  final draft = state.draft;
  final anchor = draft?.startAnchor;
  if (draft == null ||
      draft.points.isNotEmpty ||
      draft.stroke.isNotEmpty ||
      anchor is! StoredSketchAnchor ||
      anchor.sketchId != at.sketchId) {
    return null;
  }
  final (sketch, edge) = _edgeOf(read.keptSketches, at);
  if (sketch == null || edge == null) return null;
  var nearest = 0;
  var best = double.infinity;
  for (final (i, p) in sketch.lineOf(edge).indexed) {
    final d = (read.projector.toWorld(p).value - anchor.point.value).distance;
    if (d < best) (nearest, best) = (i, d);
  }
  final moved = read.anchorAt(
    sketchId: at.sketchId,
    edgeId: at.edgeId,
    position: nearest.toDouble(),
  );
  return moved == null ? null : SketchTransition(state.startedAt(moved));
}

/// Le trait parti d'une arête gardée se lève ailleurs : c'est une branche,
/// greffée là où le doigt a quitté l'arête. Ce qu'il a suivi sur elle avant
/// de la quitter ne compte pas.
///
/// Rien si le doigt ne l'a jamais quittée.
SketchTransition _releaseOffSketch(
  SketchEditorState state,
  SketchReading read,
  SketchTrail on,
) {
  final drawn = state.released().draft;
  final start = drawn?.startAnchor;
  final spot = start is StoredSketchAnchor ? start.spot : null;
  final rest = drawn == null || on.count >= drawn.points.length
      ? const <WorldOffset>[]
      : drawn.points.sublist(on.count);
  final anchor = start is StoredSketchAnchor && spot is SketchVertexSpot
      ? read.anchorAt(
          sketchId: start.sketchId,
          edgeId: spot.edgeId,
          position: on.position,
        )
      : null;
  if (!on.left || rest.isEmpty || anchor == null) {
    return SketchTransition(state.cleared());
  }
  final branch = state.startedAt(anchor).appended(rest);
  return SketchTransition(
    branch,
    effects: [
      KeepDraft(branch.draft),
      StrokeDrawn(
        DrawnStroke(from: anchor.point, points: rest, mobility: state.mobility),
      ),
    ],
  );
}

/// Rien si le crayon est déjà posé au bout de l'arête pour ouvrir un calque
/// neuf dans une autre mobilité (voir [_reopening]) : le saisir ne doit pas
/// rouvrir le calque qu'on vient de fermer, dans son ancienne mobilité.
/// Revenu à la sienne, on le prolonge.
SketchTransition? _continuing(
  SketchEditorState state,
  SketchReading read,
  Id<StoredSketch> sketchId,
  Id<StoredEdge> edgeId,
) {
  final (sketch, edge) = _edgeOf(read.keptSketches, (
    sketchId: sketchId,
    edgeId: edgeId,
  ));
  if (sketch == null || edge == null) return null;
  if (state.draft
      case SketchDraft(
        target: null,
        points: [],
        startAnchor: StoredSketchAnchor(
          sketchId: final at,
          spot: SketchVertexSpot(edgeId: final on, :final vertex),
        ),
      )
      when at == sketchId &&
          on == edgeId &&
          vertex == sketch.lineOf(edge).length - 1 &&
          state.mobility != edge.mobilities.lastOrNull?.value) {
    return SketchTransition(state);
  }
  return _adopting(state, sketch.draftOf(edge, projector: read.projector));
}

/// Un trait parti de cette même arête redessine la portion qui va de son
/// départ jusqu'ici : elle est remplacée par ce qui vient d'être dessiné,
/// dans un sens ou dans l'autre, et le tracé en mémoire s'arrête là.
SketchTransition _releaseOn(
  SketchEditorState state,
  SketchReading read,
  Id<StoredEdge> edgeId,
  double position,
  Id<StoredSketch>? sketchId,
) {
  final released = state.released();
  final drawn = released.draft;
  final start = drawn?.startAnchor;
  if (drawn == null ||
      drawn.target != null ||
      !drawn.hasSegment ||
      start is! StoredSketchAnchor) {
    return _release(state, read);
  }
  final spot = start.spot;
  final (sketch, edge) = _edgeOf(read.keptSketches, (
    sketchId: start.sketchId,
    edgeId: edgeId,
  ));
  if (spot is! SketchVertexSpot ||
      sketch == null ||
      edge == null ||
      spot.edgeId != edgeId ||
      (sketchId != null && sketchId != start.sketchId)) {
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
  return SketchTransition(
    released.cleared(),
    effects: [
      RecordWrite(
        WriteSplice(
          start.sketchId,
          edgeId,
          from: forward ? spot.vertex : end,
          to: forward ? end : spot.vertex,
          points: forward ? points : points.reversed.toList(),
          sources: forward ? sources : [StoredSpan(0, sources.last.value)],
        ),
      ),
      StrokeDrawn(
        DrawnStroke(
          from: forward
              ? start.point
              : read.projector.toWorld(sketch.lineOf(edge)[end]),
          points: forward ? drawn.points : drawn.points.reversed.toList(),
          mobility: sketch.mobility,
        ),
      ),
    ],
  );
}

/// Un calque n'a qu'une mobilité : changer de mobilité au milieu d'un tracé
/// déjà gardé le ferme, et la suite part dans un calque neuf, accroché à son
/// bout ([_reopening]), une fois les écritures en cours passées : la cible du
/// tracé en vient.
SketchTransition _choosing(SketchEditorState state, MobilityType type) {
  final draft = state.draft;
  if (draft == null ||
      !draft.hasSegment ||
      draft.mobilities.last.value == type) {
    return SketchTransition(state.choosing(type));
  }
  return SketchTransition(state, effects: [AfterWrites(SketchReopenIn(type))]);
}

SketchTransition _reopening(
  SketchEditorState state,
  SketchReading read,
  MobilityType type,
) {
  final at = state.draft?.target;
  final end = at == null
      ? null
      : read.anchorAt(sketchId: at.sketchId, edgeId: at.edgeId, position: 1e9);
  return SketchTransition(
    end == null
        ? state.choosing(type)
        : state.cleared().startedAt(end).choosing(type),
  );
}

SketchTransition? _mergingInto(
  SketchEditorState state,
  SketchReading read,
  Id<StoredSketch> source,
  Id<StoredSketch> target,
) {
  final from = _sketchOf(read.keptSketches, source);
  final into = _sketchOf(read.keptSketches, target);
  if (from == null || into == null || source == target) return null;
  if (mergedInto(into, from) == null) return null;
  return SketchTransition(
    state.target?.sketchId == source ? state.cleared() : state,
    effects: [RecordWrite(WriteMergeInto(source, target))],
  );
}

/// Le premier point d'un geste le commence, sur les tracés tels que la carte
/// les montre.
SketchRub _rubbedThrough(
  SketchEditorState state,
  SketchReading read,
  List<WorldOffset> points,
  double radius,
) {
  final current = state.rub;
  var rub = current != null && current.last != null
      ? current
      : SketchRub.over(
          current?.shown ?? read.keptSketches,
          read.projector.toWorld,
        );
  for (final p in points) {
    rub = rub.rubbedTo(p, radius: radius);
  }
  return rub;
}

/// Les segments d'une même arête se recousent du dernier au premier : les
/// sommets d'avant ne bougent pas.
SketchTransition? _snappingSeams(
  SketchEditorState state,
  List<(RubSeam, List<LatLng>)> matched,
) {
  final todo = [
    for (final (seam, points) in matched)
      if (points.isNotEmpty) (seam, points),
  ]..sort((a, b) => b.$1.vertex.compareTo(a.$1.vertex));
  if (todo.isEmpty) return null;
  return SketchTransition(
    state.withSeams(const []),
    effects: [RecordWrite(WriteSeams(todo))],
  );
}

extension SketchReadingAnchors on SketchReading {
  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche. Null si l'arête n'est plus là.
  ///
  /// Un sommet, et non le point exact du doigt : les deux pistes d'une arête
  /// sont indexés par sommet, et fourcher entre deux obligerait à les
  /// ré-interpoler.
  StoredSketchAnchor? anchorAt({
    required Id<StoredSketch> sketchId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) {
    final (sketch, edge) = _edgeOf(keptSketches, (
      sketchId: sketchId,
      edgeId: edgeId,
    ));
    if (sketch == null || edge == null) return null;

    final line = sketch.lineOf(edge);
    final vertex = position.round().clamp(0, line.length - 1);
    return StoredSketchAnchor(
      sketchId: sketchId,
      spot: SketchVertexSpot(edgeId: edgeId, vertex: vertex),
      point: projector.toWorld(line[vertex]),
    );
  }
}

/// Les calques [sketchIds] de [sketches], dans cet ordre ; null s'il en manque.
List<StoredSketch>? _sketchesIn(
  List<StoredSketch> sketches,
  List<Id<StoredSketch>> sketchIds,
) {
  final byId = {for (final p in sketches) p.id: p};
  final found = [for (final id in sketchIds) ?byId[id]];
  return found.length == sketchIds.length ? found : null;
}

StoredSketch? _sketchOf(
  List<StoredSketch> sketches,
  Id<StoredSketch> sketchId,
) => sketches.where((p) => p.id == sketchId).firstOrNull;

/// Le tracé et l'arête que [at] désigne, s'ils sont toujours là.
(StoredSketch?, StoredEdge?) _edgeOf(
  List<StoredSketch> sketches,
  SketchTarget at,
) {
  final sketch = _sketchOf(sketches, at.sketchId);
  final edge = sketch?.edges.where((e) => e.id == at.edgeId).firstOrNull;
  return (sketch, edge);
}
