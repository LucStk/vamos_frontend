import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_polyline_provider.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/entities/day/dialog/day_of_waypoint.dart';
import 'package:vamos_cartographie/screens/map/objects/route/day_junction_item.dart';
import 'package:vamos_cartographie/screens/map/objects/waypoint/providers/waypoint_item_provider.dart';

/// Le jour dont la lecture montre les étapes : celui qui est ouvert (en
/// entier ou par l'un de ses morceaux), ou celui de l'étape ouverte. Null :
/// la vue d'ensemble.
RouteDay? _shownDay(Ref ref, TripId tripId, List<RouteDay> days) {
  return switch (ref.watch(modeSelectionProvider)) {
    MapDaySegment(tripId: final t, :final endsAt) ||
    MapDayRun(tripId: final t, :final endsAt) when t == tripId =>
      days.where((d) => d.endsAt == endsAt).firstOrNull,
    MapWaypoint(tripId: final t, :final id) when t == tripId => dayOfWaypoint(
      ref.watch(waypointProvider(tripId, id)),
      days,
    ),
    _ => null,
  };
}

/// Les étapes de la lecture d'un voyage.
///
/// - Sans jours (aucune halte) : toutes les étapes.
/// - Avec des jours : aucune dans la vue d'ensemble, où seules les jonctions
///   marquent la route ([dayJunctionItems]) ; celles du jour dès qu'on y
///   entre (le jour, un de ses morceaux ou une de ses étapes). Une halte, à
///   la borne de deux jours, appartient aux deux.
List<SceneItem> tripReadyWaypointItems(
  Ref ref,
  TripId tripId,
  MapCameraReader cam,
) {
  final days = ref.watch(routeDaysProvider(tripId));
  if (days.length < 2) return ref.watch(allWaypointItemProvider(tripId, cam));

  final day = _shownDay(ref, tripId, days);
  if (day == null) return const [];

  const eps = 1e-6;
  bool inside(double a) => a >= day.from - eps && a <= day.to + eps;
  return [
    for (final id in ref.watch(allWaypointIdsProvider(tripId)))
      if (inside(
        ref.watch(waypointProvider(tripId, id).select((w) => w.anchorPosition)),
      ))
        ref.watch(waypointItemProvider(tripId, id, cam)),
  ];
}

/// Un point à chaque jonction entre deux jours : là où la halte qui termine
/// un jour commence le suivant. Rien pour un voyage sans jours.
List<SceneItem> dayJunctionItems(
  Ref ref,
  TripId tripId,
  MapCameraReader cam,
) {
  final days = ref.watch(routeDaysProvider(tripId));
  if (days.length < 2) return const [];
  final polyline = ref.watch(routePolylineProvider(tripId, cam));
  if (polyline == null) return const [];

  return [
    // Le dernier jour finit à l'arrivée : seuls les précédents ont une
    // jonction, et un jour après elle.
    for (var i = 0; i < days.length - 1; i++)
      if (days[i].endsAt case final endsAt?)
        DayJunctionItem(
          object: MapDayJunction(
            tripId: tripId,
            endsAt: endsAt,
            nextDayEndsAt: days[i + 1].endsAt,
          ),
          worldPosition: polyline.pointAt(days[i].to),
        ),
  ];
}
