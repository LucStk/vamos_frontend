import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';
import 'package:map_engine/src/modes/shared/cursor_actions.dart';
import 'package:map_engine/src/modes/shared/overlays/context_menu.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_preview_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_tool_mode.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:map_engine/src/plan_editing/plan_dispatch.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_application/trip_application.dart';

/// Le crayon : on dessine depuis la route, depuis sa pointe, ou en repassant
/// sur un tracé gardé — revenir dessus en redessine une portion, le quitter y
/// greffe une branche.
///
/// Le mode ne porte aucun état et ne lit le tracé que lorsqu'il a un choix à
/// faire : il dit ce que les gestes veulent dire, et son engine en tire les
/// conséquences.
class SketchEdition extends SketchToolMode {
  const SketchEdition(super.tripId);

  @override
  Set<Slot> get retainedSlots => {
    searchResultMarkerSlot,
    tripReturnViewSlot,
  };

  /// Quitter pendant un calcul : la proposition qu'il crée est abandonnée
  /// (l'abandon passe après lui dans la file du voyage), et sa réponse sera
  /// ignorée puisque l'attente est levée.
  @override
  Transition get closeTool {
    final leave = super.closeTool;
    return Transition.withState(
      (st) => st.isBusy
          ? leave.cancelling().running(DiscardSketchPreview(tripId: tripId))
          : leave,
    );
  }

  /// Remplace le dessin par le tracé recalé sur les voies.
  Transition snap(List<SketchSection> sections) =>
      editingPlan(tripId, (s) => s.snap(sections));

  /// Choisit la mobilité des gestes à venir. Ce qui est déjà tracé garde la
  /// sienne : changer de mobilité ouvre une portion, elle ne repeint pas le
  /// tracé.
  Transition setMobility(MobilityType type) =>
      editingPlan(tripId, (s) => s.chooseMobility(type));

  /// Efface les [count] derniers points du tracé.
  Transition erase(int count) => editingPlan(tripId, (s) => s.erase(count));

  /// On saisit le crayon : on retient où, par rapport à sa pointe.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapSketchPencil() => editingPlan(tripId, (s) => s.grab(g.position.world)),
    _ => Transition.stay(),
  };

  /// Toucher la carte ou la position de l'utilisateur y pose le curseur, d'où
  /// le panneau propose de générer une route. Sans tracé en cours, toucher une
  /// étape passe à l'édition.
  @override
  Transition onTap(TapGesture g) =>
      CursorActions.onTap(g) ??
      withPlan(
        tripId,
        (sketch) => sketch.draft == null
            ? TripEditMode.leavingToTap(tripId, g)
            : null,
      );

  /// Drag depuis un élément de route : le tracé naît ici, au point saisi.
  /// Drag depuis un tracé gardé : le tracé part de lui (voir [drawFromPlan]).
  /// Drag depuis le crayon : le tracé existe déjà, on ne touche à rien — les
  /// points du geste s'accumulent dans le tracé lui-même.
  @override
  Transition onDragStart(DragStartGesture g) {
    if (g.source case HitObject(
      object: final MapPlanEdge edge,
      detail: RouteHitDetail(:final position),
    )) {
      return _startOnPlan(edge, position);
    }
    if (g.sourceObject case final MapPlanTip tip) return _continue(tip);
    if (g.source.narrow<RouteElements>() case final hit?) {
      // Un tracé qui naît, et non la suite de celui qui est peut-être en
      // mémoire : sans cible, il fera son propre plan. Repartir de la route
      // laisse donc le précédent où il est — c'est du crayon qu'on prolonge un
      // tracé.
      return editingPlan(tripId, (s) => s.start(hit.toSketchAnchor()));
    }
    return Transition.stay();
  }

  /// En dessous, le doigt est encore « sur » son point de départ :
  /// on n'accroche pas d'ancre d'arrivée.
  static const _minAnchorTravelPx = 24.0;

  @override
  Transition onDragging(DragUpdateGesture g) {
    if (g.sourceObject case final MapPlanEdge from) {
      // Le tracé gardé d'où part le trait est collant : sous le doigt, le
      // point se pose sur lui (voir `PlanEditor.alongPlan`).
      if (_on(from, g.target) case (:final point, :final position)) {
        return editingPlan(
          tripId,
          (s) => s.alongPlan(point, position: position),
        );
      }
      return editingPlan(tripId, (s) => s.offPlan(g.position.world));
    }
    if (!_drivesTrace(g.sourceObject)) return Transition.stay();

    final target = g.travelPx < _minAnchorTravelPx
        ? null
        : g.target?.narrow<RouteElements>();
    final end = target?.toSketchAnchor();

    return editingPlan(
      tripId,
      (s) => s.extend(g.position.world, endingAt: end),
    );
  }

  /// Fin du geste : ce qui vient d'être dessiné devient une action (donc
  /// annulable d'un seul undo), et le menu du crayon s'ouvre.
  ///
  /// Parti d'un tracé gardé et relâché dessus : la portion entre les deux est
  /// redessinée, plutôt qu'une branche qui reviendrait sur son hôte.
  @override
  Transition onDragEnd(DragEndGesture g) {
    final from = g.sourceObject;
    final back = from is MapPlanEdge ? _on(from, g.target) : null;
    return Transition.overlay(
      TapMenu(HitObject(object: MapSketchPencil(), point: g.world)),
    ).dispatching(
      PlanDispatch(
        tripId,
        (s) => from is MapPlanEdge && back != null
            ? s.releaseOn(from.edgeId, back.position)
            : s.release(),
      ),
    );
  }

  /// Où [target] touche l'arête [edge], s'il la touche : le point posé sur
  /// elle, et sa position sur sa polyligne.
  static ({WorldOffset point, double position})? _on(
    MapPlanEdge edge,
    HitObject? target,
  ) => switch (target) {
    HitObject(
      object: final MapPlanEdge on,
      :final point,
      detail: RouteHitDetail(:final position),
    )
        when on == edge =>
      (point: point, position: position),
    _ => null,
  };

  /// Reprend l'arête dont [tip] est le bout : le trait la prolonge.
  static Transition _continue(MapPlanTip tip) => editingPlan(
    tip.tripId,
    (s) => s.continuePlan(planId: tip.planId, edgeId: tip.edgeId),
  );

  Transition _startOnPlan(MapPlanEdge edge, double position) => editingPlan(
    tripId,
    (s) => s.startOnPlan(
      planId: edge.planId,
      edgeId: edge.edgeId,
      position: position,
    ),
  );

  /// Le système a repris le pointeur après le spawn : on retire le tracé
  /// orphelin. Si le drag partait du crayon, le tracé existait avant, on le
  /// garde.
  @override
  Transition onDragCancel(DragCancelGesture g) =>
      g.source.narrow<RouteElements>() != null || g.sourceObject is MapPlanEdge
      ? editingPlan(tripId, (s) => s.clear())
      : Transition.stay();

  /// Écrit [draft] dans la route sans routeur, puis revient au tracé avec un
  /// tracé vide (et, pour [consumesCursor], sans curseur).
  static Transition _freehand(
    TripId tripId,
    SketchDraft draft,
    MobilityType mobilityType, {
    bool consumesCursor = false,
  }) {
    final asked = Object();

    return Transition.stay().waiting(asked).running(
      EditRoute(
        mobilityType: mobilityType,
        tripId: tripId,
        sketch: draft,
        autoRoute: false,
      ),
      then: (current, result) {
        // Annulé ou remplacé entre-temps : on ignore cette réponse.
        if (current.busy != asked) return null;
        return result.fold(
          // Retour au tracé, avec la raison de l'échec.
          (failure) => Transition.to(
            SketchEdition(tripId),
          ).dispatching(PlanDispatch(tripId, (s) => s.fail(failure))),
          (_) {
            // Le tracé est devenu de la route : plus rien à garder.
            final done = Transition.to(
              SketchEdition(tripId),
            ).dispatching(PlanDispatch(tripId, (s) => s.clear()));
            return consumesCursor
                ? done.clearSlot(searchResultMarkerSlot)
                : done;
          },
        );
      },
    );
  }

  /// Tracé de [from] jusqu'au curseur. [from] est l'arrivée de la route, ou
  /// l'origine d'un voyage sans route : alors l'origine fait partie du tracé.
  static SketchDraft _draftToCursor(
    HitObject<RouteElements> from,
    WorldOffset cursor,
    MobilityType mobility,
  ) => SketchDraft(
    startAnchor: from.toSketchAnchor(),
    opensAtAnchor: from.object is MapTripStart,
  ).appending([cursor], mobility);

  /// Itinéraire calculé de [from] jusqu'au curseur, en aperçu à valider. C'est
  /// un vrai calcul d'itinéraire, pas un tracé collé au réseau.
  static Transition routeToCursor(
    TripId tripId,
    HitObject<RouteElements> from,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => previewingTrace(
    tripId,
    _draftToCursor(from, cursor, mobilityType),
    mobilityType,
    directRoute: true,
  ).clearSlot(searchResultMarkerSlot);

  /// Itinéraire calculé de la pointe du crayon jusqu'au curseur : ce qui est
  /// déjà tracé devient des passages, le crayon se pose sur le curseur.
  /// L'arrivée accrochée à la route est abandonnée : le tracé va au curseur.
  static Transition routeFromPencil(
    TripId tripId,
    SketchDraft draft,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => previewingTrace(
    tripId,
    draft.detached().appending([cursor], mobilityType),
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
    tripId,
    _draftToCursor(from, cursor, mobilityType),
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
      .dispatching(
        PlanDispatch(
          tripId,
          (s) => s.start(
            from.toSketchAnchor(),
            opensAtAnchor: originOnly && from.object is MapTripStart,
          ),
        ),
      )
      .clearSlot(searchResultMarkerSlot);

  /// Ouvre l'outil sur un sommet d'un tracé gardé : le crayon y est posé, et
  /// ce qu'on dessine en partira comme une branche.
  ///
  /// Le tracé n'a pas de cible : son premier enregistrement fourchera l'arête
  /// hôte et lui donnera la sienne.
  static Transition startFromPlan(TripId tripId, PlanSketchAnchor anchor) =>
      Transition.to(SketchEdition(tripId))
          .dispatching(PlanDispatch(tripId, (s) => s.start(anchor)))
          .clearSlot(searchResultMarkerSlot);

  /// Prend le crayon sur un tracé gardé, sans rien dessiner : toucher un
  /// tracé gardé ouvre l'outil, d'où l'on repasse dessus.
  static Transition takePencil(TripId tripId) =>
      Transition.to(SketchEdition(tripId)).and<MapObject>(selectionSlot, null);

  /// Prend le crayon en glissant sur un tracé gardé : le trait part de lui, au
  /// sommet le plus proche de [position], et la suite du geste revient à
  /// l'outil.
  static Transition drawFromPlan(MapPlanEdge edge, double position) =>
      takePencil(edge.tripId).dispatching(
        PlanDispatch(
          edge.tripId,
          (s) => s.startOnPlan(
            planId: edge.planId,
            edgeId: edge.edgeId,
            position: position,
          ),
        ),
      );

  /// Prend le crayon en glissant depuis le bout d'un tracé gardé : le trait
  /// le prolonge, et la suite du geste revient à l'outil.
  static Transition continueFromTip(MapPlanTip tip) =>
      takePencil(tip.tripId).dispatching(
        PlanDispatch(
          tip.tripId,
          (s) => s.continuePlan(planId: tip.planId, edgeId: tip.edgeId),
        ),
      );

  /// Reprend un tracé gardé : il revient dans l'outil, tel qu'il a été
  /// dessiné, et cesse d'être désigné sur la carte.
  ///
  /// Son historique repart vide — on n'annule pas au-delà d'un rechargement
  /// (voir [SketchDraft.restored]). Le crayon reprend la mobilité où ce tracé
  /// s'est arrêté : c'est l'engine qui s'en charge en l'adoptant.
  static Transition resume(MapPlanEdge edge) => Transition.run(
    ResumeSketch(tripId: edge.tripId, planId: edge.planId, edgeId: edge.edgeId),
    then: (_, draft) => Transition.to(SketchEdition(edge.tripId))
        .dispatching(PlanDispatch(edge.tripId, (s) => s.adopt(draft)))
        .and<MapObject>(selectionSlot, null),
  );

  /// Calcule l'itinéraire du tracé en cours, sans toucher à la route, puis
  /// ouvre [SketchPreviewing]. En cas d'échec, retour au tracé.
  ///
  /// [directRoute] : voir [previewingTrace].
  static Transition previewing(
    TripId tripId,
    MobilityType mobilityType, {
    bool directRoute = false,
  }) => withPlan(tripId, (plan) {
    final draft = plan.draft;
    if (draft == null || !draft.hasSegment) return Transition.stay();
    return previewingTrace(
      tripId,
      draft,
      mobilityType,
      directRoute: directRoute,
    );
  });

  /// Idem pour un tracé donné, que l'engine adopte : on y revient si l'on
  /// abandonne l'aperçu.
  ///
  /// [directRoute] : les points du tracé sont les passages d'un vrai calcul
  /// d'itinéraire (route générée vers un point), et non un tracé dessiné à
  /// coller au réseau. [SketchPreviewing] s'en souvient pour recalculer.
  static Transition previewingTrace(
    TripId tripId,
    SketchDraft draft,
    MobilityType mobilityType, {
    bool directRoute = false,
  }) {
    final asked = Object();

    return Transition.stay()
        .waiting(asked)
        .dispatching(PlanDispatch(tripId, (plan) => plan.adopt(draft)))
        .running(
          PreviewSketch(
            tripId: tripId,
            mobilityType: mobilityType,
            sketch: draft,
            directRoute: directRoute,
          ),
          then: (current, result) {
            // Annulé ou remplacé entre-temps : on ignore cette réponse.
            if (current.busy != asked) return null;
            return result.fold(
              // Retour au tracé, avec la raison de l'échec.
              (failure) => Transition.to(SketchEdition(tripId)).dispatching(
                PlanDispatch(tripId, (plan) => plan.fail(failure)),
              ),
              (preview) => Transition.to(
                SketchPreviewing(
                  tripId,
                  preview: preview,
                  directRoute: directRoute,
                ),
              ),
            );
          },
        );
  }

  static Transition stop() =>
      Transition.withMode<SketchEdition>((s) => TripMode.open((s.tripId)));

  /// Depuis le menu ouvert sur l'origine de la route : passe en édition de
  /// tracé, ancré au départ de la route.
  static Transition startFromOrigin(HitObject<MapTripStart> hit) =>
      Transition.to(SketchEdition(hit.object.tripId)).dispatching(
        PlanDispatch(
          hit.object.tripId,
          (s) => s.start(hit.toSketchAnchor(), opensAtAnchor: true),
        ),
      );

  /// Les origines qui allongent le tracé en mémoire.
  static bool _drivesTrace(MapObject o) =>
      o is RouteElements || o is MapSketchPencil || o is MapPlanTip;
}
