// map/modes/route_edit/sketch/sketch_view.dart
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/modes/mode_view.dart';
import 'package:vamos_cartographie/map/modes/trip/dim_outside_day.dart';
import 'package:vamos_cartographie/map/modes/trip/trip_ready_points.dart';
import 'package:vamos_cartographie/map/modes/trip/trip_route_items.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/waypoint_scene.dart'
    show cursorCovers;
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/waypoints_edit.dart'
    show visibleWaypointAnchors;
import 'package:vamos_cartographie/map/modes/trip/ui/trip_ui.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/map/objects/pin/providers/pin_item_provider.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_items.dart';
import 'package:vamos_cartographie/map/objects/plan/plan_tip_item.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_item.dart';
import 'package:vamos_cartographie/map/objects/route/route.dart';

ModeView tripReadyView(TripReadyMode m) => ModeView(
  scene: SceneSpec(
    layers: [
      // Le curseur (résultat de recherche, position de l'utilisateur ou point
      // touché) est au-dessus de tout.
      (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
      (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
      // Un curseur posé sur le départ ou l'arrivée prend sa place.
      (ref, cam) => [
        if (!cursorCovers<MapTripEnd>(ref))
          ?ref.watch(tripEndItemProvider(m.tripId, cam)),
      ],
      (ref, cam) => [
        if (!cursorCovers<MapTripStart>(ref))
          ?ref.watch(tripOriginItemProvider(m.tripId, cam)),
      ],
      (ref, cam) => ref.watch(allMobilityBadgeItemProvider(m.tripId, cam)),
      // Épingles flottantes : toujours visibles, quel que soit le jour.
      (ref, cam) => ref.watch(allPinItemProvider(m.tripId, cam)),
      // Les étapes du jour ouvert (toutes, sans jours), et sous elles les
      // jonctions entre les jours.
      (ref, cam) => tripReadyWaypointItems(ref, m.tripId, cam),
      // L'étape dont la fiche est ouverte montre son ancre et le lien qui l'y
      // rattache : les deux se manipulent, sans bouton pour les activer.
      (ref, cam) => visibleWaypointAnchors(ref, m.tripId, cam),
      (ref, cam) => dayJunctionItems(ref, m.tripId, cam),
      // Les plans non validés, au-dessus de la route comme le tracé en cours
      // l'est dans l'outil. Seulement sur son propre voyage : on ne montre pas
      // à un visiteur ce que l'auteur n'a pas encore décidé.
      (ref, cam) => m.readOnly
          ? const <PlanTipItem>[]
          : planTipItems(ref, m.tripId, cam),
      (ref, cam) =>
          m.readOnly
              ? const <StoredPlanItem>[]
              : storedPlanItems(ref, m.tripId, cam),
      (ref, cam) => tripRouteItems(ref, m.tripId, cam),
    ],
    // Un jour sélectionné : le reste de la route s'efface.
    traits: [(ref, cam) => dimOutsideSelectedDay(ref, m.tripId, cam)],
  ),
  ui: () => TripReadyUi(m),
);
