import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/mode_engine/mode_state.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';
import 'package:map_engine/src/modes/shared/cursor_actions.dart';
import 'package:map_engine/src/modes/shared/overlays/context_menu.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_generating_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_action.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_draft.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_mobility_slot.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_tool_mode.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:trip_application/trip_application.dart';

/// Saisie du tracé : on dessine depuis la route, on efface, on annule, puis on
/// ajoute tel quel ou on confie au routeur.
///
/// Le mode ne porte aucun état : tout est dans [sketchDraftSlot]. Il ne décrit
/// que ce que veulent dire les gestes ici.
class SketchEdition extends SketchToolMode {
  const SketchEdition(super.tripId);

  @override
  Set<Slot> get retainedSlots => {sketchDraftSlot, searchResultMarkerSlot};

  /// Efface le tracé et son historique, et oublie ce qui était gardé.
  Transition clearTrace() => Transition.withState(
    (st) => Transition.set(sketchDraftSlot, null).running(
      DropSketch(
        tripId: tripId,
        target: st.slots.get(sketchDraftSlot)?.target,
      ),
    ),
  );

  /// Remplace le dessin par le tracé recalé sur les voies : « Ajouter »
  /// l'écrit tel quel, « Calculer » le confie au routeur.
  Transition snap(List<SketchSection> sections) => Transition.withState(
    (st) => _saving((d) => d.snapped(sections, _mobilityOf(st))),
  );

  /// Choisit la mobilité des gestes à venir. Ce qui est déjà tracé garde la
  /// sienne : changer de mobilité ouvre une portion, elle ne repeint pas le
  /// tracé.
  Transition setMobility(MobilityType type) => chooseMobility(type);

  /// La mobilité en vigueur, ou la marche à défaut de choix.
  static MobilityType _mobilityOf(ModeState st) =>
      st.slots.get(sketchMobilitySlot) ?? kDefaultMobility;

  /// Efface les [count] derniers points du tracé.
  Transition erase(int count) => _saving((d) => d.erase(count));

  /// Annule la dernière action du tracé.
  Transition undo() => _saving((d) => d.undo());

  /// Rétablit la dernière action annulée.
  Transition redo() => _saving((d) => d.redo());

  /// Applique [change] au tracé, puis garde le résultat sur l'appareil.
  ///
  /// Chaque geste achevé est donc écrit : quitter l'outil, fermer
  /// l'application ou la perdre ne coûte plus le tracé. Un tracé sans segment
  /// n'est pas un plan — il oublie ce qui était gardé. Rien n'est écrit si
  /// l'action ne change rien (un undo sans rien à annuler).
  Transition _saving(SketchDraft Function(SketchDraft draft) change) =>
      Transition.withSlot<SketchDraft>(sketchDraftSlot, (draft) {
        final next = change(draft);
        if (next == draft) return Transition.stay();
        final set = Transition.set(sketchDraftSlot, next);
        // Rien à garder : ce qui l'était est oublié.
        if (!next.hasSegment) {
          return set.running(
            DropSketch(tripId: tripId, target: next.target),
          );
        }
        return set.running(
          SaveSketch(tripId: tripId, draft: next),
          // L'enregistrement choisit l'arête d'un tracé qui vient de naître :
          // le tracé la retient, pour que le geste suivant la retrouve au lieu
          // d'en créer une autre.
          then: (_, at) => Transition.update(
            sketchDraftSlot,
            (d) => d.targetedAt(at),
          ),
        );
      });

  /// On saisit le crayon : on retient où, par rapport à sa pointe.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapSketchPencil() => Transition.update(
      sketchDraftSlot,
      (d) => d.grabbedAt(g.position.world),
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
        (st) => st.slots.get(sketchDraftSlot) == null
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
      return Transition.set(
        sketchDraftSlot,
        SketchDraft(startAnchor: RouteSketchAnchor(hit)),
      );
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
    final end = target == null ? null : RouteSketchAnchor(target);

    return Transition.withState(
      (st) => Transition.update(
        sketchDraftSlot,
        (d) =>
            d.extendStroke(g.position.world, _mobilityOf(st)).endingAt(end),
      ),
    );
  }

  /// Fin du geste : ce qui vient d'être dessiné devient une action (donc
  /// annulable d'un seul undo), et le menu du crayon s'ouvre.
  @override
  Transition onDragEnd(DragEndGesture g) => Transition.withState((st) {
    final menu = Transition.overlay(
      TapMenu(HitObject(object: MapSketchPencil(), point: g.world)),
    );
    final draft = st.slots.get(sketchDraftSlot);
    if (draft == null) return menu;

    final next = draft.endStroke();
    if (next == draft) return menu;
    return menu.and(sketchDraftSlot, next).running(
      SaveSketch(tripId: tripId, draft: next),
      then: (_, at) =>
          Transition.update(sketchDraftSlot, (d) => d.targetedAt(at)),
    );
  });

  /// Le système a repris le pointeur après le spawn : on retire le tracé
  /// orphelin. Si le drag partait du crayon, le tracé existait avant, on le
  /// garde.
  @override
  Transition onDragCancel(DragCancelGesture g) =>
      g.source.narrow<RouteElements>() != null
      ? Transition.set(sketchDraftSlot, null)
      : Transition.stay();

  /// Valide le tracé tel qu'il a été dessiné, sans routeur (sections DRAWN).
  /// Le tracé est effacé et on reste ici pour en enchaîner un autre.
  Transition validateFreehand(MobilityType mobilityType) =>
      Transition.withSlot<SketchDraft>(sketchDraftSlot, (draft) {
        if (!draft.hasSegment) return Transition.stay();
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
    final generating = SketchGenerating(tripId);

    return Transition.to(generating).running(
      EditRoute(
        mobilityType: mobilityType,
        tripId: tripId,
        sketch: draft,
        autoRoute: false,
      ),
      then: (current, result) {
        final m = current.mode;
        // Annulé ou remplacé entre-temps : on ignore cette réponse.
        if (m is! SketchGenerating || m.token != generating.token) {
          return null;
        }
        return result.fold(
          // Retour au tracé, avec la raison de l'échec.
          (failure) => Transition.to(
            SketchEdition(tripId),
          ).and(sketchDraftSlot, draft.failing(failure)),
          (_) {
            // Le tracé est devenu de la route : plus rien à garder.
            final done = Transition.to(SketchEdition(tripId))
                .clearSlot(sketchDraftSlot)
                .running(
                  DropSketch(tripId: tripId, target: draft.target),
                );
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
    startAnchor: RouteSketchAnchor(from),
    opensAtAnchor: from.object is MapTripStart,
  ).appending([cursor], mobility);

  /// Itinéraire calculé de [from] jusqu'au curseur, en aperçu à valider. C'est
  /// un vrai calcul d'itinéraire, pas un tracé collé au réseau.
  static Transition routeToCursor(
    TripId tripId,
    HitObject<RouteElements> from,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => SketchGenerating.previewTrace(
    tripId,
    _draftToCursor(from, cursor, mobilityType),
    mobilityType,
    directRoute: true,
  ).clearSlot(searchResultMarkerSlot);

  /// Itinéraire calculé de la pointe du crayon ([draft]) jusqu'au curseur : ce
  /// qui est déjà tracé devient des passages, le crayon se pose sur le curseur.
  /// L'arrivée accrochée à la route est abandonnée : le tracé va au curseur.
  static Transition routeFromPencil(
    TripId tripId,
    SketchDraft draft,
    WorldOffset cursor,
    MobilityType mobilityType,
  ) => SketchGenerating.previewTrace(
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
      .and(
        sketchDraftSlot,
        SketchDraft(
          startAnchor: RouteSketchAnchor(from),
          opensAtAnchor: originOnly && from.object is MapTripStart,
        ),
      )
      .clearSlot(searchResultMarkerSlot);

  /// Reprend un tracé gardé : il revient dans l'outil, tel qu'il a été
  /// dessiné, et cesse d'être désigné sur la carte.
  ///
  /// Son historique repart vide — on n'annule pas au-delà d'un rechargement
  /// (voir [SketchDraft.restored]).
  static Transition resume(MapPlanEdge edge) => Transition.run(
    ResumeSketch(tripId: edge.tripId, planId: edge.planId, edgeId: edge.edgeId),
    then: (_, draft) => Transition.to(SketchEdition(edge.tripId))
        .and(sketchDraftSlot, draft)
        .and<MapObject>(selectionSlot, null)
        // Le crayon reprend la modalité où le tracé s'est arrêté : sans ça, on
        // le prolongerait dans celle du dernier tracé de la route, semée à
        // l'ouverture du voyage.
        .and(sketchMobilitySlot, draft.mobilities.lastOrNull?.value),
  );

  /// Demande l'itinéraire du tracé, sans l'ajouter à la route.
  Transition preview(MobilityType mobilityType) =>
      SketchGenerating.preview(tripId, mobilityType);

  static Transition stop() =>
      Transition.withMode<SketchEdition>((s) => TripMode.open((s.tripId)));

  /// Depuis le menu ouvert sur l'origine de la route : passe en édition de
  /// tracé, ancré au départ de la route.
  static Transition startFromOrigin(HitObject<MapTripStart> hit) =>
      Transition.to(SketchEdition(hit.object.tripId))
          .and(
            sketchDraftSlot,
            SketchDraft(
              startAnchor: RouteSketchAnchor(hit),
              opensAtAnchor: true,
            ),
          );

  /// Les deux seules origines qui pilotent le tracé.
  static bool _drivesTrace(MapObject o) =>
      o is RouteElements || o is MapSketchPencil;
}
