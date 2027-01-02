import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/shared/commands/pin_command.dart';
import 'package:trip_map_modes/src/modes/shared/cursor_actions.dart';
import 'package:trip_map_modes/src/modes/shared/slots/lifted_point_slot.dart';
import 'package:trip_map_modes/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:trip_map_modes/src/modes/shared/slots/selection_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';
import 'package:trip_map_modes/src/modes/trip/commands/edit_trip_command.dart';
import 'package:trip_map_modes/src/modes/trip/trip_ready_mode.dart';
import 'package:trip_map_modes/src/modes/trip_edit/sketch/sketch_lining_mode.dart';
import 'package:trip_map_modes/src/modes/trip_edit/waypoint/commands/waypoint_command.dart';
import 'package:trip_application/trip_application.dart';

/// La fin de la route, tenue au doigt, en [at] : l'application la colle au
/// calque le plus proche, et la route la suit. [dropped] : lâchée là.
///
/// Saisie au départ du voyage ([fromStart]), elle ne vaut que tant que la
/// route n'a aucun point : c'est alors là qu'elle finit.
final class RouteEndDrag {
  const RouteEndDrag({
    required this.at,
    this.fromStart = false,
    this.dropped = false,
  });

  final WorldOffset at;
  final bool fromStart;
  final bool dropped;
}

/// La fin de la route, tenue au doigt.
const routeEndDragSlot = Slot<RouteEndDrag>('routeEndDrag');

/// Édition du trip, aucun outil actif : les gestes agissent sur les objets
/// existants de la carte.
///
/// - Carte : un appui long ou un clic droit y pose le curseur (qui se
///   glisse), dont le menu propose d'y placer un pin. Sur la route, ou sur
///   son départ / son arrivée, il s'y accroche. Un simple toucher retire le
///   curseur posé.
/// - Point d'intérêt : le toucher ouvre son menu (nom, catégorie, y placer
///   un pin).
/// - Étape : la toucher ou la glisser la sélectionne (halo et ancre
///   apparaissent) ; la glisser la déplace (ou glisse son ancre le long de la
///   route), relâcher enregistre. Tout autre geste sur la carte la désélectionne.
/// - Fin de la route : la glisser l'avance ou la recule sur les calques
///   ([routeEndDragSlot]).
/// - Ligne : ses bouts se glissent sans l'outil Lignes, et la désignent ;
///   désignée, tous ses points et le milieu de ses segments se glissent
///   aussi (voir [LineReshaping]).
final class TripEditMode extends TripMode with LineReshaping {
  const TripEditMode(super.tripId);

  /// Un panneau est ouvert (curseur ou étape sélectionnée) ?
  static bool _hasPanel(ModeState st) =>
      st.slots.get(searchResultMarkerSlot) != null ||
      st.slots.get(selectionSlot) is MapWaypoint ||
      st.slots.get(selectionSlot) is MapSketchEdge ||
      st.slots.get(selectionSlot) is MapPin;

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
  /// lecture du trip, avec cette étape sélectionnée. Null pour tout autre
  /// toucher, que l'outil traite lui-même.
  static Transition? leavingToTap(TripId tripId, TapGesture g) {
    final edit = Transition.to(TripReadyMode(tripId, readOnly: false));
    return switch (g.element) {
      final MapWaypoint waypoint => edit.and<MapObject>(
        selectionSlot,
        waypoint,
      ),
      // Le curseur ne se pose plus d'un toucher : on quitte l'outil, rien de
      // plus.
      MapLocalization() || null => edit,
      _ => null,
    };
  }

  /// Supprime l'étape, puis la désélectionne.
  Transition removeWaypoint(WaypointId id) => Transition.run(
    RemoveWaypoint(tripId: tripId, waypointId: id),
    then: (_, _) => Transition.set<MapObject>(selectionSlot, null),
  );

  /// Supprime le calque de la ligne désignée, puis la désélectionne.
  /// Annuler le rend.
  Transition removeSketchEdge(MapSketchEdge edge) =>
      Transition.set<MapObject>(selectionSlot, null).running(
        DropSketch(tripId: tripId, sketchId: edge.sketchId),
      );

  /// Supprime le pin désigné, puis le désélectionne.
  Transition removePin(MapPin pin) => Transition.set<MapObject>(
    selectionSlot,
    null,
  ).running(DeletePin(tripId: tripId, pinId: pin.id));

  /// Abandonne la sélection (« Annuler » de la mini-barre).
  Transition get deselect => Transition.set<MapObject>(selectionSlot, null);

  /// Toucher autre chose qu'une étape (ou son ancre) l'abandonne : on
  /// désélectionne dès le contact, avant même de savoir si c'est un tap, un
  /// glissé de carte ou un début de tracé.
  @override
  Transition onPointerDown(PressGesture g) => switch (g.element) {
    MapWaypoint() || MapWaypointAnchor() || MapPin() => Transition.stay(),
    _ => Transition.withState(
      (st) => switch (st.slots.get(selectionSlot)) {
        MapWaypoint() || MapPin() => Transition.set<MapObject>(
          selectionSlot,
          null,
        ),
        _ => null,
      },
    ),
  };

  /// Le curseur se pose en tenant l'appui, ou d'un clic droit : là où l'on
  /// appuie, sur la position de l'utilisateur, ou accroché à la route.
  @override
  bool get actsOnLongPress => true;

  @override
  Transition onLongPress(LongPressGesture g) => _pressCursor(g);

  @override
  Transition onSecondaryTap(SecondaryTapGesture g) => _pressCursor(g);

  Transition _pressCursor(PointGesture g) {
    if (g.element case MapLocalization(:final position)) {
      return _placeCursor(position);
    }
    if (g.element case MapPoi(:final position)) return _placeCursor(position);
    final onRoute = g.hit?.narrow<RouteElements>();
    if (onRoute != null) return _placeCursor(onRoute.point, anchor: onRoute);
    return switch (g.element) {
      null => _placeCursor(g.world),
      _ => Transition.stay(),
    };
  }

  @override
  Transition onTap(TapGesture g) {
    // La carte, la route ou la position de l'utilisateur : un toucher retire
    // le curseur posé, et ferme ce qui était ouvert. C'est l'appui long qui
    // le pose.
    if (g.element case null || MapLocalization() || RouteElements()) {
      return closeTool;
    }

    return switch (g.element) {
      final MapWaypoint waypoint => _select(waypoint),
      // Un point d'intérêt : son menu, et rien d'autre d'ouvert.
      final MapPoi poi => closeTool.withOverlay(
        TapMenu(HitObject(object: poi, point: poi.position)),
      ),
      // Une portion de tracé gardé, ou un pin : le toucher les désigne, et
      // leur menu s'ouvre.
      final MapSketchEdge edge => _select(edge),
      // Un point d'une ligne : la ligne entière.
      MapLineVertex(:final sketchId, :final edgeId) ||
      MapLineMidpoint(
        :final sketchId,
        :final edgeId,
      ) => _select(
        MapSketchEdge(tripId: tripId, sketchId: sketchId, edgeId: edgeId),
      ),
      // Toucher le pin dont le menu est ouvert le referme.
      final MapPin pin => Transition.withState(
        (st) => st.slots.get(selectionSlot) == pin ? deselect : _select(pin),
      ),
      // Le bout d'un tracé gardé prend le crayon, pour le prolonger.
      // MapSketchTip() => SketchEdition.takePencil(tripId),
      // L'ancre d'une étape et le curseur se manipulent en les glissant.
      MapWaypointAnchor() || MapSearchResult() => Transition.stay(),
      _ => closeTool,
    };
  }

  /// Glisser une étape ou son ancre la sélectionne (halo, ancre visible) ;
  /// [onDragging] s'occupe du déplacement. La route, elle, ne se sélectionne
  /// plus ici : voir `TripReadyMode.onDragStart`.
  @override
  Transition onDragStart(DragStartGesture g) => switch (g.source) {
    // Depuis son bout, on le prolonge.
    // HitObject(object: final MapSketchTip tip) => SketchEdition.continueFromTip(
    //   tip,
    // ),
    HitObject(object: final MapWaypoint waypoint) => _select(waypoint),
    // Un pin, ou le curseur, se déplace au doigt ; son menu se retire
    // jusqu'au lâcher. Voir [onDragging] et [onDragEnd].
    HitObject(object: MapPin() || MapSearchResult()) => Transition.set(
      liftedPointSlot,
      true,
    ),
    HitObject(object: MapWaypointAnchor(:final waypointId)) => _select(
      MapWaypoint(id: waypointId, tripId: tripId),
    ),
    HitObject(object: final o && (MapTripEnd() || MapTripStart())) =>
      Transition.set(
        routeEndDragSlot,
        RouteEndDrag(at: g.world, fromStart: o is MapTripStart),
      ),
    // Un point d'une ligne se glisse, et la ligne est désignée : ses autres
    // points paraissent.
    HitObject(
      object: final o &&
          (MapLineVertex(:final sketchId, :final edgeId) ||
              MapLineMidpoint(:final sketchId, :final edgeId)),
    ) =>
      _select(
        MapSketchEdge(tripId: tripId, sketchId: sketchId, edgeId: edgeId),
      ).and(lineToolSlot, LineReshaping.grabbed(o, g.world)),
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

  /// Le curseur lâché sur une aménité s'y pose, comme d'un appui long : le
  /// pin qu'on y place lui sera lié. Accroché à la route, il y reste.
  Transition _dropCursor() => Transition.withState((st) {
    final lowered = Transition.set(liftedPointSlot, null);
    final cursor = st.slots.get(searchResultMarkerSlot);
    if (cursor == null || cursor.anchor != null) return lowered;
    return Transition.withScope<AppCommandScope>((scope) {
      final poi = scope.poiNear(cursor.point, within: MapPoi.reach);
      if (poi == null) return lowered;
      return CursorActions.place(
        scope.camera.latLngToWorldOffset(poi.position),
      ).clearSlot(liftedPointSlot);
    });
  });

  @override
  Transition onDragging(DragUpdateGesture g) => switch ((
    g.source.object,
    g.detail,
  )) {
    (MapSearchResult(), _) => _dragCursor(g),
    (MapLineVertex() || MapLineMidpoint(), _) => dragLinePoint(g),
    (MapTripEnd() || MapTripStart(), _) => _dragRouteEnd(g.world),
    (MapPin(:final id), _) => Transition.run(
      PatchPinPosition(tripId: tripId, pinId: id, position: g.position.world),
    ),
    // Étape déplacée librement, ou accrochée à l'objet survolé.
    (MapWaypoint(:final id), _) => Transition.run(
      PatchWaypointPosition(
        position: waypointDrop(g),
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

  /// Relâcher une étape ou son ancre : on enregistre côté serveur. Un pin
  /// lâché est désigné : son menu revient, comme celui du curseur.
  @override
  Transition onDragEnd(DragEndGesture g) => switch (g.source.object) {
    MapLineVertex() || MapLineMidpoint() => dropLinePoint(),
    MapTripEnd() || MapTripStart() => _dragRouteEnd(g.world, dropped: true),
    final MapPin pin => Transition.set<MapObject>(selectionSlot, pin)
        .clearSlot(searchResultMarkerSlot)
        .clearSlot(liftedPointSlot)
        .running(CommitPinMove(tripId: tripId, pinId: pin.id)),
    MapSearchResult() => _dropCursor(),
    MapWaypoint(:final id) => Transition.run(
      CommitWaypoint(tripId: tripId, waypointId: id),
    ),
    MapWaypointAnchor(:final waypointId) => Transition.run(
      CommitWaypoint(tripId: tripId, waypointId: waypointId),
    ),
    _ => Transition.stay(),
  };

  @override
  Transition onDragCancel(DragCancelGesture g) => Transition.set(
    liftedPointSlot,
    null,
  ).clearSlot(lineToolSlot).clearSlot(routeEndDragSlot);

  Transition _dragRouteEnd(WorldOffset at, {bool dropped = false}) =>
      Transition.withSlot<RouteEndDrag>(
        routeEndDragSlot,
        (d) => Transition.set(
          routeEndDragSlot,
          RouteEndDrag(at: at, fromStart: d.fromStart, dropped: dropped),
        ),
      );

  /// Où une étape glissée se pose : sur l'objet survolé, sauf un tracé
  /// gardé — il n'est cible que pour le crayon.
  static WorldOffset waypointDrop(DragUpdateGesture g) => switch (g.target) {
    null || HitObject(object: MapSketchEdge()) => g.position.world,
    final target => target.point,
  };

  Transition deleteTripRoute() => Transition.run(
    DeleteRoute(tripId: tripId),
    then: (_, data) =>
        data.fold((l) => Transition.stay(), (_) => TripMode.open(tripId)),
  );
}
