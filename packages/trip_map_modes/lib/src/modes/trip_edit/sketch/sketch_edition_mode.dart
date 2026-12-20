import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:trip_map_modes/src/modes/shared/slots/selection_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';
import 'package:trip_map_modes/src/modes/trip_edit/sketch/commands/sketch_command.dart';
import 'package:trip_map_modes/src/modes/trip_edit/sketch/sketch_tool_mode.dart';
import 'package:trip_map_modes/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:trip_map_modes/src/sketch_editing/sketch_dispatch.dart';
import 'package:trip_map_modes/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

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
  Set<Slot> get retainedSlots => {searchResultMarkerSlot, tripReturnViewSlot};

  /// Remplace le dessin par le tracé recalé sur les voies.
  Transition snap(List<SketchSection> sections) =>
      editingSketch(tripId, .snap(sections));

  /// Choisit la mobilité des gestes à venir. Ce qui est déjà tracé garde la
  /// sienne : changer de mobilité ouvre une portion, elle ne repeint pas le
  /// tracé.
  Transition setMobility(MobilityType type) =>
      editingSketch(tripId, .chooseMobility(type));

  /// Efface les [count] derniers points du tracé.
  Transition erase(int count) => editingSketch(tripId, .erase(count));

  /// On saisit le crayon : on retient où, par rapport à sa pointe.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapSketchPencil() => editingSketch(tripId, .grab(g.position.world)),
    _ => Transition.stay(),
  };

  /// Toucher la carte ou la position de l'utilisateur y pose le curseur, d'où
  /// le panneau propose de générer une route. Sans tracé en cours, toucher une
  /// étape passe à l'édition.
  @override
  Transition onTap(TapGesture g) =>
      _designating(g) ?? //CursorActions.onTap(g) ??
      withSketch(
        tripId,
        (sketch) =>
            sketch.draft == null ? TripEditMode.leavingToTap(tripId, g) : null,
      );

  /// Toucher une portion de tracé gardé ou un pin repose le crayon : on passe
  /// à l'édition, où il est désigné et son menu ouvert.
  Transition? _designating(TapGesture g) => switch (g.element) {
    final MapSketchEdge o => _designate(o),
    final MapPin o => _designate(o),
    _ => null,
  };

  Transition _designate(MapObject o) =>
      Transition.to(TripEditMode(tripId)).and<MapObject>(selectionSlot, o);

  /// Drag depuis un élément de route : le tracé naît ici, au point saisi.
  /// Drag depuis un tracé gardé : le tracé part de lui (voir
  /// `SketchIntent.startOnSketch`).
  /// Drag depuis le crayon : le tracé existe déjà, on ne touche à rien — les
  /// points du geste s'accumulent dans le tracé lui-même.
  @override
  Transition onDragStart(DragStartGesture g) {
    if (g.source case HitObject(
      object: final MapSketchEdge edge,
      detail: RouteHitDetail(:final position),
    )) {
      return _startOnSketch(edge, position);
    }
    if (g.sourceObject case final MapSketchTip tip) return _continue(tip);
    if (g.source.narrow<RouteElements>() case final hit?) {
      // Un tracé qui naît, et non la suite de celui qui est peut-être en
      // mémoire : sans cible, il fera son propre tracé. Repartir de la route
      // laisse donc le précédent où il est — c'est du crayon qu'on prolonge un
      // tracé.
      return editingSketch(tripId, .start(hit.toSketchAnchor()));
    }
    return Transition.stay();
  }

  /// En dessous, le doigt est encore « sur » son point de départ :
  /// on n'accroche pas d'ancre d'arrivée.
  static const _minAnchorTravelPx = 24.0;

  @override
  Transition onDragging(DragUpdateGesture g) {
    if (g.sourceObject case final MapSketchEdge from) {
      // Le tracé gardé d'où part le trait est collant : sous le doigt, le
      // point se pose sur lui (voir `SketchIntent.alongSketch`).
      if (_on(from, g.target) case (:final point, :final position)) {
        return editingSketch(tripId, .alongSketch(point, position: position));
      }
      return editingSketch(tripId, .offSketch(g.position.world));
    }
    if (!_drivesTrace(g.sourceObject)) return Transition.stay();

    final target = g.travelPx < _minAnchorTravelPx
        ? null
        : g.target?.narrow<RouteElements>();
    final end = target?.toSketchAnchor();

    return editingSketch(tripId, .extend(g.position.world, endingAt: end));
  }

  /// Fin du geste : ce qui vient d'être dessiné devient une action (donc
  /// annulable d'un seul undo), et le menu du crayon s'ouvre.
  ///
  /// Parti d'un tracé gardé et relâché sur une arête : la portion entre les
  /// deux est redessinée, plutôt qu'une branche qui reviendrait sur son hôte
  /// (voir `SketchIntent.releaseOn`).
  @override
  Transition onDragEnd(DragEndGesture g) {
    final from = g.sourceObject;
    final back = switch (g.target) {
      HitObject(
        object: final MapSketchEdge on,
        detail: RouteHitDetail(:final position),
      ) =>
        (edge: on, position: position),
      _ => null,
    };
    return Transition.overlay(
      TapMenu(HitObject(object: MapSketchPencil(), point: g.world)),
    ).dispatching(
      SketchDispatch(
        tripId,
        from is MapSketchEdge && back != null
            ? .releaseOn(
                back.edge.edgeId,
                back.position,
                sketchId: back.edge.sketchId,
              )
            : .release(),
      ),
    );
  }

  /// Où [target] touche l'arête [edge], s'il la touche : le point posé sur
  /// elle, et sa position sur sa polyligne.
  static ({WorldOffset point, double position})? _on(
    MapSketchEdge edge,
    HitObject? target,
  ) => switch (target) {
    HitObject(
      object: final MapSketchEdge on,
      :final point,
      detail: RouteHitDetail(:final position),
    )
        when on == edge =>
      (point: point, position: position),
    _ => null,
  };

  /// Reprend l'arête dont [tip] est le bout : le trait la prolonge.
  static Transition _continue(MapSketchTip tip) => editingSketch(
    tip.tripId,
    .continueSketch(sketchId: tip.sketchId, edgeId: tip.edgeId),
  );

  Transition _startOnSketch(MapSketchEdge edge, double position) =>
      editingSketch(
        tripId,
        .startOnSketch(
          sketchId: edge.sketchId,
          edgeId: edge.edgeId,
          position: position,
        ),
      );

  /// Le système a repris le pointeur après le spawn : on retire le tracé
  /// orphelin. Si le drag partait du crayon, le tracé existait avant, on le
  /// garde.
  @override
  Transition onDragCancel(DragCancelGesture g) =>
      g.source.narrow<RouteElements>() != null ||
          g.sourceObject is MapSketchEdge
      ? editingSketch(tripId, .clear())
      : Transition.stay();

  /// Ouvre l'outil de tracé, le crayon posé sur [from] (le curseur). Si la
  /// route n'a pas encore de point ([originOnly]), l'origine ouvre le tracé,
  /// comme dans [startFromOrigin].
  static Transition startFromCursor(
    TripId tripId,
    HitObject<RouteElements> from, {
    bool originOnly = false,
  }) => Transition.to(SketchEdition(tripId))
      .dispatching(
        SketchDispatch(
          tripId,
          .start(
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
  static Transition startFromSketch(TripId tripId, StoredSketchAnchor anchor) =>
      Transition.to(SketchEdition(tripId))
          .dispatching(SketchDispatch(tripId, .start(anchor)))
          .clearSlot(searchResultMarkerSlot);

  /// Prend le crayon sur un tracé gardé, sans rien dessiner : toucher un
  /// tracé gardé ouvre l'outil, d'où l'on repasse dessus.
  static Transition takePencil(TripId tripId) =>
      Transition.to(SketchEdition(tripId)).and<MapObject>(selectionSlot, null);

  /// Prend le crayon en glissant depuis le bout d'un tracé gardé : le trait
  /// le prolonge, et la suite du geste revient à l'outil.
  static Transition continueFromTip(MapSketchTip tip) =>
      takePencil(tip.tripId).dispatching(
        SketchDispatch(
          tip.tripId,
          .continueSketch(sketchId: tip.sketchId, edgeId: tip.edgeId),
        ),
      );

  /// Reprend un tracé gardé : il revient dans l'outil, tel qu'il a été
  /// dessiné, et cesse d'être désigné sur la carte.
  ///
  /// Son historique repart vide — on n'annule pas au-delà d'un rechargement
  /// (voir [SketchDraft.restored]). Le crayon reprend la mobilité où ce tracé
  /// s'est arrêté : c'est l'engine qui s'en charge en l'adoptant.
  static Transition resume(MapSketchEdge edge) => Transition.run(
    ResumeSketch(
      tripId: edge.tripId,
      sketchId: edge.sketchId,
      edgeId: edge.edgeId,
    ),
    then: (_, draft) => Transition.to(SketchEdition(edge.tripId))
        .dispatching(SketchDispatch(edge.tripId, .adopt(draft)))
        .and<MapObject>(selectionSlot, null),
  );

  static Transition stop() =>
      Transition.withMode<SketchEdition>((s) => TripMode.open((s.tripId)));

  /// Depuis le menu ouvert sur l'origine de la route : passe en édition de
  /// tracé, ancré au départ de la route.
  static Transition startFromOrigin(HitObject<MapTripStart> hit) =>
      Transition.to(SketchEdition(hit.object.tripId)).dispatching(
        SketchDispatch(
          hit.object.tripId,
          .start(hit.toSketchAnchor(), opensAtAnchor: true),
        ),
      );

  /// Les origines qui allongent le tracé en mémoire.
  static bool _drivesTrace(MapObject o) =>
      o is RouteElements || o is MapSketchPencil || o is MapSketchTip;
}
