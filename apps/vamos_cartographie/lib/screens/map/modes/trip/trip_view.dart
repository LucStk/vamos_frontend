// map/modes/route_edit/sketch/sketch_view.dart
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/dim_outside_day.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/trip_ready_points.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/trip_route_items.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/waypoint_scene.dart'
    show cursorCovers;
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/waypoints_edit.dart'
    show visibleWaypointAnchors;
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_ui.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_items.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_item.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';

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
      // Les étapes du jour ouvert (toutes, sans jours), et sous elles les
      // jonctions entre les jours.
      (ref, cam) => tripReadyWaypointItems(ref, m.tripId, cam),
      // L'étape dont la fiche est ouverte montre son ancre et le lien qui l'y
      // rattache : les deux se manipulent, sans bouton pour les activer.
      (ref, cam) =>
          visibleWaypointAnchors(ref, m.tripId, cam, withStays: false),
      (ref, cam) => dayJunctionItems(ref, m.tripId, cam),
      (ref, cam) => tripRouteItems(ref, m.tripId, cam),
      // Les calques, sous la route : seules leurs parties pas encore validées
      // en dépassent, en fond gris transparent que le doigt ne voit pas.
      // Seulement sur son propre voyage : on ne montre pas à un visiteur ce
      // que l'auteur n'a pas encore décidé. Les épingles, elles, ne sont qu'à
      // l'édition.
      (ref, cam) => m.readOnly
          ? const <StoredSketchItem>[]
          : storedSketchItems(ref, m.tripId, cam, muted: true),
    ],
    // Un jour sélectionné : le reste de la route s'efface.
    traits: [(ref, cam) => dimOutsideSelectedDay(ref, m.tripId, cam)],
  ),
  ui: () => TripReadyUi(m),
);
