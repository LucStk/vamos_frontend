import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/cursor_actions.dart';
import 'package:map_engine/src/modes/shared/overlays/context_menu.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_generating_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_action.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_history.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_history_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_tool_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/slots/sketch_trace.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:trip_application/trip_application.dart';

class SketchEdition extends SketchToolMode {
  const SketchEdition(super.tripId, {this.failure, this.dragStartPointCount});

  /// Échec de la dernière demande (validation, prévisualisation), à afficher
  /// dans le panneau. Disparaît dès que le tracé est modifié (redessiné,
  /// effacé) ou qu'une nouvelle demande est lancée.
  final Failure? failure;

  /// Nombre de points au début du drag en cours. Sert à calculer le delta
  /// pour empiler un seul [AppendAction] au [onDragEnd].
  final int? dragStartPointCount;

  /// Toute modification du tracé fait disparaître l'échec affiché.
  Transition _editingTrace(Transition t) =>
      failure == null ? t : t.switchingTo(SketchEdition(tripId));

  /// Efface le tracé et l'historique.
  Transition clearTrace() => _editingTrace(
    Transition.set(sketchTraceSlot, null)
        .and(sketchHistorySlot, null),
  );

  /// Remplace le dessin par le tracé recalé [path] : « Ajouter » l'écrit tel
  /// quel, « Calculer » le confie au routeur.
  Transition snapTrace(List<WorldOffset> path) => Transition.withState((st) {
    final trace = st.slots.get(sketchTraceSlot);
    if (trace == null) return null;
    final history = st.slots.get(sketchHistorySlot) ?? SketchHistory.empty;

    return _editingTrace(
      Transition.set(sketchTraceSlot, trace.snappedTo(path)).and(
        sketchHistorySlot,
        history.push(SnapAction(path)),
      ),
    );
  });

  /// Efface les [count] derniers points du tracé.
  Transition erase(int count) => Transition.withState((st) {
    final trace = st.slots.get(sketchTraceSlot);
    if (trace == null || trace.points.isEmpty) return null;

    final history = st.slots.get(sketchHistorySlot) ?? SketchHistory.empty;
    final updated = history.push(EraseAction(count));
    final startPoint = trace.points.isNotEmpty &&
            trace.points.first.value == trace.startAnchor.point.value
        ? trace.startAnchor.point
        : null;
    final points = updated.resolve(startPoint: startPoint);

    return _editingTrace(
      Transition.set(sketchHistorySlot, updated).and(
        sketchTraceSlot,
        trace.copyWith(points: points),
      ),
    );
  });

  /// Annule la dernière action du tracé.
  Transition undo() => Transition.withState((st) {
    final history = st.slots.get(sketchHistorySlot);
    final trace = st.slots.get(sketchTraceSlot);
    if (history == null || !history.canUndo || trace == null) return null;

    final undone = history.undo();
    final startPoint = trace.points.isNotEmpty &&
            trace.points.first.value == trace.startAnchor.point.value
        ? trace.startAnchor.point
        : null;
    final points = undone.resolve(startPoint: startPoint);

    return _editingTrace(
      Transition.set(sketchHistorySlot, undone).and(
        sketchTraceSlot,
        trace.copyWith(points: points),
      ),
    );
  });

  /// Rétablit la dernière action annulée.
  Transition redo() => Transition.withState((st) {
    final history = st.slots.get(sketchHistorySlot);
    final trace = st.slots.get(sketchTraceSlot);
    if (history == null || !history.canRedo || trace == null) return null;

    final redone = history.redo();
    final startPoint = trace.points.isNotEmpty &&
            trace.points.first.value == trace.startAnchor.point.value
        ? trace.startAnchor.point
        : null;
    final points = redone.resolve(startPoint: startPoint);

    return _editingTrace(
      Transition.set(sketchHistorySlot, redone).and(
        sketchTraceSlot,
        trace.copyWith(points: points),
      ),
    );
  });

  @override
  Set<Slot> get retainedSlots => {
    sketchTraceSlot,
    sketchHistorySlot,
    searchResultMarkerSlot,
  };

  /// On saisit le segment : le tracé démarre à ce point.
  /// On saisit le crayon : on retient où, par rapport à sa pointe.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapSketchPencil() => _editingTrace(
      Transition.update(sketchTraceSlot, (t) => t.grabbedAt(g.position.world)),
    ),
    _ => Transition.stay(),
  };

  /// Toucher la carte ou la position de l'utilisateur y pose le curseur, d'où
  /// le panneau propose de générer une route. Sans tracé en cours, toucher une
  /// étape passe à l'édition.
  @override
  Transition onTap(TapGesture g) =>
      CursorActions.onTap(g) ??
      Transition.withState(
        (st) => st.slots.get(sketchTraceSlot) == null
            ? TripEditMode.leavingToTap(tripId, g)
            : null,
      );

  /// Drag depuis un élément de route : le tracé naît ici, au point saisi.
  /// Drag depuis le Pencil : le tracé existe déjà, on ne touche à rien.
  /// Mémorise le nombre de points pour calculer le delta au [onDragEnd].
  @override
  Transition onDragStart(DragStartGesture g) {
    if (g.source.narrow<RouteElements>() case final hit?) {
      return _editingTrace(
        Transition.set(sketchTraceSlot, SketchTrace(startAnchor: hit))
            .and(sketchHistorySlot, SketchHistory.empty),
      ).switchingTo(SketchEdition(tripId, dragStartPointCount: 0));
    }
    // Pencil : le tracé existe déjà, on retient le nombre de points actuel.
    return Transition.withState((st) {
      final count = st.slots.get(sketchTraceSlot)?.points.length ?? 0;
      return Transition.stay().switchingTo(
        SketchEdition(tripId, failure: failure, dragStartPointCount: count),
      );
    });
  }

  /// En dessous, le doigt est encore « sur » son point de départ :
  /// on n'accroche pas d'ancre d'arrivée.
  static const _minAnchorTravelPx = 24.0;

  @override
  Transition onDragging(DragUpdateGesture g) {
    if (!_drivesTrace(g.sourceObject)) return Transition.stay();

    final end = g.travelPx < _minAnchorTravelPx
        ? null
        : g.target?.narrow<RouteElements>();

    return _editingTrace(
      Transition.update(
        sketchTraceSlot,
        (t) => t.add(g.position.world).endingAt(end),
      ),
    );
  }

  @override
  Transition onDragEnd(DragEndGesture g) => Transition.withState((st) {
    final trace = st.slots.get(sketchTraceSlot);
    final startCount = dragStartPointCount ?? 0;

    // Points ajoutés pendant ce drag.
    final newPoints = trace != null && trace.points.length > startCount
        ? trace.points.sublist(startCount)
        : <WorldOffset>[];

    final base = Transition.overlay(
      TapMenu(HitObject(object: MapSketchPencil(), point: g.world)),
    );

    if (newPoints.isEmpty) return base;

    final history = st.slots.get(sketchHistorySlot) ?? SketchHistory.empty;
    return base.and(sketchHistorySlot, history.push(AppendAction(newPoints)));
  });

  /// Le système a repris le pointeur après le spawn : on retire le tracé
  /// orphelin. Si le drag partait du Pencil, le tracé existait avant, on le garde.
  @override
  Transition onDragCancel(DragCancelGesture g) =>
      g.source.narrow<RouteElements>() != null
      ? _editingTrace(Transition.set(sketchTraceSlot, null))
      : Transition.stay();

  /// Valide le tracé tel qu'il a été dessiné, sans routeur (sections DRAWN).
  /// Le tracé est effacé et on reste ici pour en enchaîner un autre.
  Transition validateFreehand(MobilityType mobilityType) =>
      Transition.withSlot<SketchTrace>(sketchTraceSlot, (trace) {
        if (!trace.hasSegment) return Transition.stay();
        return _freehand(this, trace, mobilityType);
      });

  /// Écrit [trace] dans la route sans routeur, puis revient à [editing] avec
  /// un tracé vide (et, pour [consumesCursor], sans curseur).
  static Transition _freehand(
    SketchEdition editing,
    SketchTrace trace,
    MobilityType mobilityType, {
    bool consumesCursor = false,
  }) {
    final tripId = editing.tripId;
    final generating = SketchGenerating(tripId, editing);

    return Transition.to(generating).running(
      EditRoute(
        mobilityType: mobilityType,
        tripId: tripId,
        sketch: trace,
        autoRoute: false,
      ),
      then: (current, result) {
        final m = current.mode;
        // Annulé ou remplacé entre-temps : on ignore cette réponse.
        if (m is! SketchGenerating || m.token != generating.token) {
          return null;
        }
        return result.fold(
          (failure) => Transition.to(
            SketchEdition(tripId, failure: failure),
          ), // retour au tracé
          (_) {
            final done = Transition.to(editing).clearSlot(sketchTraceSlot);
            return consumesCursor
                ? done.clearSlot(searchResultMarkerSlot)
                : done;
          },
        );
      },
    );
  }

  /// Tracé de [from] jusqu'au curseur. [from] est l'arrivée de la route, ou
  /// l'origine d'un voyage sans route : alors l'origine fait partie du tracé,
  /// comme dans [startFromOrigin].
  static SketchTrace _traceToCursor(
    HitObject<RouteElements> from,
    WorldOffset cursor,
  ) => SketchTrace(
    startAnchor: from,
    points: from.object is MapTripStart ? [from.point, cursor] : [cursor],
  );

  /// Itinéraire calculé de [from] jusqu'au curseur, en aperçu à valider. C'est
  /// un vrai calcul d'itinéraire, pas un tracé collé au réseau.
  static Transition routeToCursor(
    TripId tripId,
    HitObject<RouteElements> from,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => SketchGenerating.previewTrace(
    tripId,
    _traceToCursor(from, cursor),
    mobilityType,
    directRoute: true,
  ).clearSlot(searchResultMarkerSlot);

  /// Itinéraire calculé de la pointe du crayon ([trace]) jusqu'au curseur : ce
  /// qui est déjà tracé devient des passages, le crayon se pose sur le curseur.
  /// L'arrivée accrochée à la route est abandonnée : le tracé va au curseur.
  static Transition routeFromPencil(
    TripId tripId,
    SketchTrace trace,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => SketchGenerating.previewTrace(
    tripId,
    trace.detached().copyWith(
      points: [
        // Une route sans point : l'origine fait partie du tracé, comme dans
        // [startFromOrigin].
        if (trace.points.isEmpty && trace.startAnchor.object is MapTripStart)
          trace.startAnchor.point,
        ...trace.points,
        cursor,
      ],
    ),
    mobilityType,
    directRoute: true,
  ).clearSlot(searchResultMarkerSlot);

  /// Ligne droite de [from] jusqu'au curseur, écrite directement.
  static Transition straightToCursor(
    TripId tripId,
    HitObject<RouteElements> from,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => _freehand(
    SketchEdition(tripId),
    _traceToCursor(from, cursor),
    mobilityType,
    consumesCursor: true,
  );

  /// Ouvre l'outil de tracé, le crayon posé sur [from] (le curseur). Si la
  /// route n'a pas encore de point ([originOnly]), l'origine ouvre le tracé,
  /// comme dans [startFromOrigin].
  static Transition startFromCursor(
    TripId tripId,
    HitObject<RouteElements> from, {
    bool originOnly = false,
  }) => Transition.to(SketchEdition(tripId))
      .and(
        sketchTraceSlot,
        SketchTrace(
          startAnchor: from,
          points: originOnly && from.object is MapTripStart
              ? [from.point]
              : const [],
        ),
      )
      .and(sketchHistorySlot, SketchHistory.empty)
      .clearSlot(searchResultMarkerSlot);

  /// Demande l'itinéraire du tracé, sans l'ajouter à la route.
  Transition preview(MobilityType mobilityType) =>
      SketchGenerating.preview(tripId, mobilityType);

  static Transition stop() =>
      Transition.withMode<SketchEdition>((s) => TripMode.open((s.tripId)));

  /// Depuis le menu ouvert sur l'origine de la route : passe en édition de
  /// tracé, ancré au départ de la route.
  static Transition startFromOrigin(HitObject<MapTripStart> hit) =>
      Transition.to(SketchEdition(hit.object.tripId))
          .and(sketchTraceSlot, SketchTrace(startAnchor: hit, points: [hit.point]))
          .and(sketchHistorySlot, SketchHistory.empty);

  /// Les deux seules origines qui pilotent le tracé.
  static bool _drivesTrace(MapObject o) =>
      o is RouteElements || o is MapSketchPencil;
}
