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
import 'package:trip_application/trip_application.dart';

/// Saisie du tracé : on dessine depuis la route, on efface, on annule, puis on
/// ajoute tel quel ou on confie au routeur.
///
/// Le mode ne porte aucun état et ne lit le tracé que lorsqu'il a un choix à
/// faire : il dit ce que les gestes veulent dire, et son engine en tire les
/// conséquences.
class SketchEdition extends SketchToolMode {
  const SketchEdition(super.tripId);

  @override
  Set<Slot> get retainedSlots => {searchResultMarkerSlot};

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

  /// Efface le tracé et son historique. L'engine en tire les conséquences :
  /// ce qui était gardé est oublié.
  Transition clearTrace() => editingPlan(tripId, (s) => s.clear());

  /// Remplace le dessin par le tracé recalé sur les voies : « Ajouter »
  /// l'écrit tel quel, « Calculer » le confie au routeur.
  Transition snap(List<SketchSection> sections) =>
      editingPlan(tripId, (s) => s.snap(sections));

  /// Choisit la mobilité des gestes à venir. Ce qui est déjà tracé garde la
  /// sienne : changer de mobilité ouvre une portion, elle ne repeint pas le
  /// tracé.
  Transition setMobility(MobilityType type) =>
      editingPlan(tripId, (s) => s.chooseMobility(type));

  /// Efface les [count] derniers points du tracé.
  Transition erase(int count) => editingPlan(tripId, (s) => s.erase(count));

  /// Annule la dernière action du tracé.
  Transition undo() => editingPlan(tripId, (s) => s.undo());

  /// Rétablit la dernière action annulée.
  Transition redo() => editingPlan(tripId, (s) => s.redo());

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
  /// Drag depuis le crayon : le tracé existe déjà, on ne touche à rien — les
  /// points du geste s'accumulent dans le tracé lui-même.
  @override
  Transition onDragStart(DragStartGesture g) {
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
  @override
  Transition onDragEnd(DragEndGesture g) => Transition.overlay(
    TapMenu(HitObject(object: MapSketchPencil(), point: g.world)),
  ).dispatching(PlanDispatch(tripId, (s) => s.release()));

  /// Le système a repris le pointeur après le spawn : on retire le tracé
  /// orphelin. Si le drag partait du crayon, le tracé existait avant, on le
  /// garde.
  @override
  Transition onDragCancel(DragCancelGesture g) =>
      g.source.narrow<RouteElements>() != null
      ? editingPlan(tripId, (s) => s.clear())
      : Transition.stay();

  /// Valide le tracé tel qu'il a été dessiné, sans routeur (sections DRAWN).
  /// Le tracé est effacé et on reste ici pour en enchaîner un autre.
  Transition validateFreehand(MobilityType mobilityType) =>
      withPlan(tripId, (sketch) {
        final draft = sketch.draft;
        if (draft == null || !draft.hasSegment) return Transition.stay();
        return _freehand(tripId, draft, mobilityType);
      });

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

  /// Ouvre l'outil sur une portion d'un tracé gardé : le crayon se pose sur
  /// sa première borne, et ce qu'on dessine remplacera ce qui est entre les
  /// deux.
  ///
  /// L'arête gardée reste affichée pendant ce temps : on voit ce qu'on
  /// remplace, et à quoi le trait neuf va se recoudre.
  static Transition startRedraw(
    TripId tripId, {
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
  }) => Transition.to(SketchEdition(tripId))
      .dispatching(
        PlanDispatch(
          tripId,
          (plan) => plan.startRedraw(
            planId: planId,
            edgeId: edgeId,
            from: from,
            to: to,
          ),
        ),
      )
      .clearSlot(searchResultMarkerSlot);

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

  /// Demande l'itinéraire du tracé, sans l'ajouter à la route.
  Transition preview(MobilityType mobilityType) =>
      previewing(tripId, mobilityType);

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

  /// Les deux seules origines qui pilotent le tracé.
  static bool _drivesTrace(MapObject o) =>
      o is RouteElements || o is MapSketchPencil;
}
