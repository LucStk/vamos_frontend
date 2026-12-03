import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/drag_detail.dart';
import 'package:map_engine/src/domain/map_hit.dart';
import 'package:map_engine/src/domain/objects/objects.dart';
import 'package:map_engine/src/gesture_engine/gesture_engine.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/mode_engine/mode_state.dart';
import 'package:map_engine/src/modes/shared/cursor_actions.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip/commands/edit_trip_command.dart';
import 'package:map_engine/src/modes/trip/trip_ready_mode.dart';
import 'package:map_engine/src/modes/trip_edit/plan/commands/plan_command.dart';
import 'package:map_engine/src/modes/trip_edit/plan/select_plan_mode.dart';
import 'package:map_engine/src/modes/trip_edit/waypoint/commands/waypoint_command.dart';
import 'package:trip_application/trip_application.dart';

/// Édition du trip, aucun outil actif : les gestes agissent sur les objets
/// existants de la carte.
///
/// - Carte : toucher un endroit libre y pose le curseur (qui se glisse). Sur
///   la route, ou sur son départ / son arrivée, il s'y accroche : le panneau
///   propose de tracer à partir de là. Ailleurs : créer une étape, ou tracer
///   jusque-là.
/// - Étape : la toucher ou la glisser la sélectionne (halo et ancre
///   apparaissent) ; la glisser la déplace (ou glisse son ancre le long de la
///   route), relâcher enregistre. Tout autre geste sur la carte la désélectionne.
final class TripEditMode extends TripMode {
  const TripEditMode(super.tripId);

  /// Un panneau est ouvert (curseur ou étape sélectionnée) ?
  static bool _hasPanel(ModeState st) =>
      st.slots.get(searchResultMarkerSlot) != null ||
      st.slots.get(selectionSlot) is MapWaypoint;

  /// Retour : d'abord refermer le panneau ouvert, ensuite seulement quitter
  /// l'édition pour la lecture.
  @override
  Transition get back =>
      Transition.withState((st) => _hasPanel(st) ? closeTool : exit);

  /// Ici, « fermer » retire le curseur et désélectionne l'étape.
  @override
  Transition get closeTool => Transition.withState(
    (st) => CursorActions.clear().and<MapObject>(
      selectionSlot,
      tripSelectionOnly(st.slots.get(selectionSlot)),
    ),
  );

  /// Sélectionne un objet de la carte ; le curseur, s'il y en avait un,
  /// s'efface.
  Transition _select(MapObject object) => Transition.set<MapObject>(
    selectionSlot,
    object,
  ).clearSlot(searchResultMarkerSlot);

  /// Pose le curseur en [point] et abandonne la sélection (sauf celle du trip
  /// lui-même).
  Transition _placeCursor(
    WorldOffset point, {
    HitObject<RouteElements>? anchor,
  }) => Transition.withState(
    (st) => CursorActions.place(point, anchor: anchor).and<MapObject>(
      selectionSlot,
      tripSelectionOnly(st.slots.get(selectionSlot)),
    ),
  );

  /// Pose le curseur sur [point] (résultat de recherche, par exemple) : toute
  /// autre sélection est abandonnée.
  Transition placeCursorAt(WorldOffset point) => _placeCursor(point);

  /// Depuis un outil : toucher une étape ou la carte quitte l'outil pour la
  /// lecture du trip, avec cette étape sélectionnée ou le curseur posé à cet
  /// endroit. Null pour tout autre toucher, que l'outil traite lui-même.
  static Transition? leavingToTap(TripId tripId, TapGesture g) {
    final edit = Transition.to(TripReadyMode(tripId, readOnly: false));
    return switch (g.element) {
      final MapWaypoint waypoint => edit.and<MapObject>(
        selectionSlot,
        waypoint,
      ),
      MapLocalization(:final position) => edit.and(
        searchResultMarkerSlot,
        SearchResultMarker(point: position),
      ),
      null => edit.and(
        searchResultMarkerSlot,
        SearchResultMarker(point: g.world),
      ),
      _ => null,
    };
  }

  /// Supprime l'étape, puis la désélectionne.
  Transition removeWaypoint(WaypointId id) => Transition.run(
    RemoveWaypoint(tripId: tripId, waypointId: id),
    then: (_, _) => Transition.set<MapObject>(selectionSlot, null),
  );

  /// Oublie le plan gardé du voyage.
  ///
  /// Sans argument parce qu'il n'y en a qu'un pour l'instant. Le jour où
  /// l'utilisateur en gardera plusieurs, c'est l'arête désignée qui dira
  /// lequel.
  Transition removePlan(MapPlanEdge edge) => Transition.set<MapObject>(
    selectionSlot,
    null,
  ).running(
    DropPlanEdge(
      tripId: tripId,
      planId: edge.planId,
      edgeId: edge.edgeId,
    ),
  );

  /// Renomme le plan désigné : plusieurs tracés se ressemblent vite, et c'est
  /// le nom qui les distingue.
  Transition renamePlan(MapPlanEdge edge, String? title) => Transition.run(
    RenamePlan(tripId: tripId, planId: edge.planId, title: title),
  );

  /// Toucher autre chose qu'une étape (ou son ancre) l'abandonne : on
  /// désélectionne dès le contact, avant même de savoir si c'est un tap, un
  /// glissé de carte ou un début de tracé.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapWaypoint() || MapWaypointAnchor() => Transition.stay(),
    _ => Transition.withState(
      (st) => st.slots.get(selectionSlot) is MapWaypoint
          ? Transition.set<MapObject>(selectionSlot, null)
          : null,
    ),
  };

  @override
  Transition onTap(TapGesture g) {
    // La position de l'utilisateur : le curseur s'y pose.
    if (g.element case MapLocalization(:final position)) {
      return _placeCursor(position);
    }

    // Route, départ ou arrivée : le curseur s'y accroche.
    final onRoute = g.hit?.narrow<RouteElements>();
    if (onRoute != null) return _placeCursor(onRoute.point, anchor: onRoute);

    return switch (g.element) {
      final MapWaypoint waypoint => _select(waypoint),
      // Un plan non validé : le toucher le désigne, le panneau propose d'en
      // faire quelque chose.
      final MapPlanEdge edge => _select(edge),
      // L'ancre d'une étape et le curseur se manipulent en les glissant.
      MapWaypointAnchor() || MapSearchResult() => Transition.stay(),
      _ => _placeCursor(g.hit?.point ?? g.world),
    };
  }

  /// Glisser une étape ou son ancre la sélectionne (halo, ancre visible) ;
  /// [onDragging] s'occupe du déplacement. La route, elle, ne se sélectionne
  /// plus ici : voir `TripReadyMode.onDragStart`.
  @override
  Transition onDragStart(DragStartGesture g) => switch (g.source) {
    // Glisser sur un tracé gardé en sélectionne une portion : le même geste
    // que sur la route, pour lui donner sa mobilité.
    HitObject(
      object: final MapPlanEdge edge,
      detail: RouteHitDetail(:final position),
    ) =>
      SelectPlanMode.start(edge, position),
    HitObject(object: final MapWaypoint waypoint) => _select(waypoint),
    HitObject(object: MapWaypointAnchor(:final waypointId)) => _select(
      MapWaypoint(id: waypointId, tripId: tripId),
    ),
    _ => Transition.stay(),
  };

  /// Le curseur suit le doigt, et s'accroche à la route qu'il survole.
  Transition _dragCursor(DragUpdateGesture g) {
    final onRoute = g.target?.narrow<RouteElements>();
    return CursorActions.place(
      onRoute?.point ?? g.position.world,
      anchor: onRoute,
    );
  }

  @override
  Transition onDragging(DragUpdateGesture g) => switch ((
    g.source.object,
    g.detail,
  )) {
    (MapSearchResult(), _) => _dragCursor(g),
    // Étape déplacée librement, ou accrochée à l'objet survolé.
    (MapWaypoint(:final id), _) => Transition.run(
      PatchWaypointPosition(
        position: g.target?.point ?? g.position.world,
        tripId: tripId,
        waypointId: id,
      ),
    ),
    // Ancre d'une étape glissée le long de la route.
    (MapWaypointAnchor(:final waypointId), RouteDragDetail(:final position)) =>
      Transition.run(
        PatchWaypointAnchorPosition(
          tripId: tripId,
          waypointId: waypointId,
          position: position,
        ),
      ),
    _ => Transition.stay(),
  };

  /// Relâcher une étape ou son ancre : on enregistre côté serveur.
  @override
  Transition onDragEnd(DragEndGesture g) => switch (g.source.object) {
    MapWaypoint(:final id) => Transition.run(
      CommitWaypoint(tripId: tripId, waypointId: id),
    ),
    MapWaypointAnchor(:final waypointId) => Transition.run(
      CommitWaypoint(tripId: tripId, waypointId: waypointId),
    ),
    _ => Transition.stay(),
  };

  Transition deleteTripRoute() => Transition.run(
    DeleteRoute(tripId: tripId),
    then: (_, data) =>
        data.fold((l) => Transition.stay(), (_) => TripMode.open(tripId)),
  );
}
