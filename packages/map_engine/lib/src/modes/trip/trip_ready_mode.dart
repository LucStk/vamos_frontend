import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/gesture_engine/map_gesture.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/explore/explore_mode.dart';
import 'package:map_engine/src/modes/place_origin/place_origin_mode.dart';
import 'package:map_engine/src/modes/shared/cursor_actions.dart';
import 'package:map_engine/src/modes/shared/slots/pending_waypoint_slot.dart';
import 'package:map_engine/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';
import 'package:map_engine/src/modes/shared/slots/trip_return_view_slot.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';
import 'package:map_engine/src/modes/trip/commands/edit_trip_command.dart';
import 'package:map_engine/src/modes/trip_edit/waypoint/commands/waypoint_command.dart';
import 'package:map_engine/src/modes/trip/slots/route_frontier_slot.dart';
import 'package:map_engine/src/modes/trip_edit/route/commands/route_command.dart';
import 'package:map_engine/src/modes/trip_edit/route/select_route_mode.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/sketch_edition_mode.dart';
import 'package:map_engine/src/modes/trip_edit/trip_edit_mode.dart';
import 'package:map_engine/src/modes/shared/slots/lifted_point_slot.dart';
import 'package:trip_application/trip_application.dart';

final class TripReadyMode extends TripMode {
  const TripReadyMode(super.tripId, {this.readOnly = true});
  final bool readOnly;

  /// Ouvre la fiche du voyage (la sélection porte alors le trip lui-même).
  Transition get showInfo => Transition.set<MapObject>(
    selectionSlot,
    MapTrip(tripId),
  ).clearSlot(searchResultMarkerSlot);

  /// Ferme la fiche ouverte, quelle qu'elle soit : plus rien n'est sélectionné.
  Transition get closeSheet => Transition.set<MapObject>(selectionSlot, null);

  /// Passe à l'édition du trip (réservé au propriétaire : l'interface ne
  /// propose le bouton qu'hors lecture seule).
  ///
  /// La fiche ouverte est retenue ([tripReturnViewSlot]) pour être rouverte
  /// en sortant de l'édition, puis fermée : l'édition commence sans rien de
  /// sélectionné ni de curseur.
  Transition get edit => Transition.withState(
    (st) => Transition.to(TripEditMode(tripId))
        .and(tripReturnViewSlot, TripReturnView(st.slots.get(selectionSlot)))
        .and<MapObject>(selectionSlot, null)
        .clearSlot(searchResultMarkerSlot),
  );

  /// Déplacer le départ (voyage qui n'a encore que son origine) : un mode
  /// dédié, où le point suit le doigt, puis retour ici.
  Transition get moveOrigin => Transition.to(PlaceExistingTripOrigin(tripId));

  /// Tracer depuis le départ, le crayon déjà posé dessus : inutile de toucher
  /// l'origine d'abord.
  Transition sketchFromOrigin(WorldOffset origin) =>
      SketchEdition.startFromOrigin(
        HitObject(object: MapTripStart(tripId), point: origin),
      );

  /// Envoie au serveur la position posée du doigt, et ferme l'attente.
  Transition confirmWaypoint(WaypointId id) =>
      _clearPending.running(CommitWaypoint(tripId: tripId, waypointId: id));

  /// Renonce au déplacement posé du doigt : l'étape revient où le serveur la
  /// sait. De quoi défaire une fausse manipulation.
  Transition cancelWaypoint(WaypointId id) =>
      _clearPending.running(RollbackWaypoint(tripId: tripId, waypointId: id));

  Transition get _clearPending =>
      Transition.set<WaypointId>(pendingWaypointSlot, null);

  /// Supprime l'étape, sa fiche se referme. Était atteignable par le panneau
  /// du déplacement, qui n'existe plus : sa fiche la porte maintenant.
  Transition removeWaypoint(WaypointId id) => Transition.run(
    RemoveWaypoint(tripId: tripId, waypointId: id),
    then: (_, _) => _clearPending.and<MapObject>(selectionSlot, null),
  );

  /// Quitte le voyage pour l'explorateur, où il reste en avant : le panneau
  /// s'y ouvre sur sa carte.
  Transition get toExplore => Transition.to(
    ExploreMode(),
  ).and<MapObject>(selectionSlot, MapTrip(tripId));

  /// Remonte d'un niveau : morceau → jour, puis fiche fermée ; sans fiche
  /// ouverte, on quitte le trip pour l'explorateur.
  @override
  Transition get back => Transition.withState((st) {
    // Un curseur posé : le retour le retire d'abord.
    if (st.slots.get(searchResultMarkerSlot) != null) {
      return CursorActions.clear();
    }
    final selected = st.slots.get(selectionSlot);
    return switch (selected) {
      MapDayRun(:final tripId, :final endsAt) => Transition.set<MapObject>(
        selectionSlot,
        MapDaySegment(tripId: tripId, endsAt: endsAt),
      ),
      MapTrip() ||
      MapDaySegment() ||
      MapWaypoint() ||
      MapMobilitySpan() => Transition.set<MapObject>(selectionSlot, null),
      // Rien d'ouvert : on quitte le voyage.
      _ => toExplore,
    };
  });

  /// Pose le curseur en [point] (sur [anchor] s'il repose sur le départ ou
  /// l'arrivée de la route) : aucune fiche ne reste ouverte.
  Transition _placeCursor(
    WorldOffset point, {
    HitObject<RouteElements>? anchor,
  }) => CursorActions.place(
    point,
    anchor: anchor,
  ).and<MapObject>(selectionSlot, null);

  /// Pose le curseur sur [point] (résultat de recherche, par exemple) : toute
  /// fiche ouverte se referme.
  Transition placeCursorAt(WorldOffset point) => _placeCursor(point);

  /// Sélectionne [object] (ou désélectionne tout si null) ; le curseur, s'il y
  /// en avait un, s'efface.
  ///
  /// Un déplacement en attente de confirmation n'est pas abandonné en
  /// quittant la fiche : [pendingWaypointSlot] est retenu par [TripMode], et
  /// rouvrir l'étape ramène de quoi confirmer ou renoncer. Rien n'étant parti
  /// au serveur, il n'y a rien à défaire entre-temps.
  Transition _select(MapObject? object) =>
      Transition.set<MapObject>(selectionSlot, object)
          .clearSlot(searchResultMarkerSlot);

  @override
  Transition onTap(TapGesture g) {
    final e = g.element;

    // Propriétaire : la position de l'utilisateur, le départ et l'arrivée de la
    // route reçoivent le curseur (qui propose alors de tracer, de créer une
    // étape). Toucher le curseur lui-même ne change rien : son panneau est là.
    if (!readOnly) {
      if (e case MapLocalization(:final position)) {
        return _placeCursor(position);
      }
      if (e is MapSearchResult) return Transition.stay();
      // Un tracé non validé : le toucher prend le crayon, pour repasser
      // dessus.
      // Une portion de tracé gardé, ou un pin : le toucher passe en édition,
      // où il est désigné et son menu ouvert.
      if (e is MapPlanEdge || e is MapPin) {
        return Transition.to(
          TripEditMode(tripId),
        ).and<MapObject>(selectionSlot, e);
      }
      if (e is MapPlanTip) return SketchEdition.takePencil(tripId);
      final end = g.hit?.narrow<RouteElements>();
      if (end != null && (e is MapTripStart || e is MapTripEnd)) {
        return _placeCursor(end.point, anchor: end);
      }
    }

    // Un jour est sélectionné : en toucher un morceau l'ouvre ; toucher le
    // morceau ouvert revient au jour.
    if (g.hit case HitObject(
      object: MapDaySegment(:final endsAt),
      detail: DayRunHitDetail(:final spanId),
    )) {
      return Transition.withState((st) {
        final current = st.slots.get(selectionSlot);
        final sameDay = switch (current) {
          MapDaySegment(endsAt: final a) || MapDayRun(endsAt: final a) =>
            a == endsAt,
          _ => false,
        };
        // Autre jour, ou rien : sélection d'un jour, comme d'habitude.
        if (!sameDay) return _select(e);

        final run = MapDayRun(tripId: tripId, endsAt: endsAt, spanId: spanId);
        return _select(
          current == run ? MapDaySegment(tripId: tripId, endsAt: endsAt) : run,
        );
      });
    }

    if (e is MapObject &&
        (e is MapWaypoint || e is MapMobilitySpan || e is MapDaySegment)) {
      return Transition.withState((st) {
        final current = st.slots.get(selectionSlot);
        // même élément => on désélectionne, sinon on sélectionne le nouveau
        return _select(current == e ? null : e);
      });
    }

    // Dans le vide : un curseur posé s'efface, la fiche d'un jour, d'un
    // morceau ou d'une étape se referme ; sinon (rien d'ouvert, ou la fiche
    // du voyage), on quitte le voyage pour l'explorateur. Plus de curseur
    // posé ici. Sur un élément non sélectionnable : tout se referme.
    if (e == null) {
      return Transition.withState((st) {
        if (st.slots.get(searchResultMarkerSlot) != null) {
          return CursorActions.clear();
        }
        return switch (st.slots.get(selectionSlot)) {
          null || MapTrip() => toExplore,
          _ => _select(null),
        };
      });
    }
    return _select(null);
  }

  /// Le propriétaire pose un curseur en tenant son appui : l'interface le
  /// montre pendant qu'il appuie. Rien à montrer en lecture seule.
  @override
  bool get actsOnLongPress => !readOnly;

  /// Appui long ou clic droit (propriétaire) : le curseur se pose sous le
  /// doigt, accroché à la route quand c'est elle qu'on tient. Son panneau
  /// propose alors de créer une étape ici et, selon l'accroche, de tracer
  /// depuis ce point ou d'y mener la route.
  @override
  Transition onLongPress(LongPressGesture g) => _pressCursor(g);

  @override
  Transition onSecondaryTap(SecondaryTapGesture g) => _pressCursor(g);

  Transition _pressCursor(PointGesture g) {
    if (readOnly) return Transition.stay();
    // Sur la route, le curseur s'y pose exactement (point projeté) et garde
    // son accroche ; ailleurs, il se pose là où l'on a appuyé.
    final onRoute = g.hit?.narrow<RouteElements>();
    return _placeCursor(onRoute?.point ?? g.world, anchor: onRoute);
  }

  /// Le curseur suit le doigt, et s'accroche à la route qu'il survole.
  ///
  /// L'étape dont la fiche est ouverte se manipule aussi directement : on la
  /// glisse (elle se pose où on la lâche, ou accrochée à l'objet survolé) ou
  /// on glisse son ancre le long de la route. Rien ne part au serveur ici :
  /// seul le local bouge, jusqu'à [confirmWaypoint].
  @override
  Transition onDragging(DragUpdateGesture g) {
    if (g.source.object is MapSearchResult) {
      final onRoute = g.target?.narrow<RouteElements>();
      return CursorActions.place(
        onRoute?.point ?? g.position.world,
        anchor: onRoute,
      );
    }
    if (readOnly) return Transition.stay();
    // La poignée de frontière, elle, ne touche à rien : elle suit le doigt, et
    // c'est au lâcher que la route s'allonge. Seule l'arrivée prolongée par un
    // tracé donne ce détail.
    if (g.detail case FrontierDragDetail(:final position)) {
      return Transition.update(routeFrontierSlot, (d) => d.movedTo(position));
    }
    return Transition.withState((st) {
      final open = _openWaypoint(st.slots.get(selectionSlot));
      if (open == null) return Transition.stay();
      return switch ((g.source.object, g.detail)) {
        (MapWaypoint(:final id), _) when id == open => Transition.run(
          PatchWaypointPosition(
            position: TripEditMode.waypointDrop(g),
            tripId: tripId,
            waypointId: open,
          ),
        ),
        (
          MapWaypointAnchor(:final waypointId),
          RouteDragDetail(:final position),
        )
            when waypointId == open =>
          Transition.run(
            PatchWaypointAnchorPosition(
              tripId: tripId,
              waypointId: open,
              position: position,
            ),
          ),
        _ => Transition.stay(),
      };
    });
  }

  /// L'étape dont la fiche est ouverte : la seule que l'on manipule. Null si
  /// la sélection est autre chose, ou porte un autre voyage.
  WaypointId? _openWaypoint(MapObject? selected) =>
      selected is MapWaypoint && selected.tripId == tripId
      ? selected.id
      : null;

  /// Lâcher l'étape ou son ancre n'enregistre pas : sa fiche demande d'abord
  /// confirmation. Tout autre glissement garde le menu de fin de geste.
  @override
  Transition onDragEnd(DragEndGesture g) {
    // Frontière lâchée : la route s'allonge pour de bon, sans aperçu — le
    // geste lui-même a servi de visée. Le slot vide (glissement ordinaire de
    // l'arrivée, sans tracé) annule l'action.
    if (g.sourceObject is MapTripEnd) {
      return Transition.withSlot<RouteFrontierDrag>(routeFrontierSlot, (drag) {
        final cleared = Transition.set(routeFrontierSlot, null);
        // Un échec ne se voit pas : la lecture du voyage n'a pas de panneau
        // pour le dire, et rien n'a bougé entre-temps — la carte reste juste.
        //
        // L'attente, elle, se voit : la route est réécrite puis ses portions
        // reposées une par une, ce qui fait plusieurs allers-retours. Sans
        // elle, on relâchait la poignée et la carte sautait sans prévenir.
        return drag.moved
            ? cleared
                  .waiting(Object())
                  .running(MoveRouteFrontier(tripId: tripId, to: drag.at))
            : cleared;
      });
    }
    final dragged = switch (g.sourceObject) {
      MapWaypoint(:final id) || MapWaypointAnchor(waypointId: final id) => id,
      _ => null,
    };
    if (dragged == null || readOnly) return super.onDragEnd(g);
    return Transition.withState((st) {
      // Seule l'étape ouverte a pu bouger : pour une autre, rien n'a été
      // posé, donc rien à confirmer.
      if (_openWaypoint(st.slots.get(selectionSlot)) != dragged) {
        return super.onDragEnd(g);
      }
      return Transition.set<WaypointId>(pendingWaypointSlot, dragged);
    });
  }

  /// Glisser sur la route (propriétaire) : la sélection d'une portion commence
  /// au point saisi. Le reste du geste est reçu par [SelectRouteMode]. En
  /// lecture seule, rien : la carte se déplace comme d'habitude.
  @override
  Transition onDragStart(DragStartGesture g) {
    if (readOnly) return Transition.stay();
    return switch (g.source) {
      // L'arrivée prolongée par un tracé non validé est une poignée de
      // frontière : le détail de frontière ne vient que dans ce cas, et c'est
      // lui qui distingue ce geste de la sélection de portion ci-dessous.
      HitObject(
        object: MapTripEnd(),
        detail: FrontierHitDetail(:final position),
      ) =>
        Transition.set(
          routeFrontierSlot,
          RouteFrontierDrag(from: position, at: position),
        ),
      // Glisser sur un tracé gardé prend le crayon et y repasse.
      HitObject(
        object: final MapPlanEdge edge,
        detail: RouteHitDetail(:final position),
      ) =>
        SketchEdition.drawFromPlan(edge, position),
      // Depuis son bout, on le prolonge.
      HitObject(object: final MapPlanTip tip) => SketchEdition.continueFromTip(
        tip,
      ),
      // Un pin se déplace en édition, où le geste s'annule.
      HitObject(object: MapPin()) => Transition.to(
        TripEditMode(tripId),
      ).and(liftedPointSlot, true),
      HitObject(
        object:
            MapMobilitySpan() ||
            MapDaySegment() ||
            MapTripStart() ||
            MapTripEnd(),
        detail: RouteHitDetail(:final position) ||
            DayRunHitDetail(:final position),
      ) => SelectRouteMode.start(tripId, position),
      _ => Transition.stay(),
    };
  }

  Transition deleteTripRoute() => Transition.run(
    DeleteRoute(tripId: tripId),
    then: (_, data) =>
        data.fold((l) => Transition.stay(), (_) => TripMode.open(tripId)),
  );
}
