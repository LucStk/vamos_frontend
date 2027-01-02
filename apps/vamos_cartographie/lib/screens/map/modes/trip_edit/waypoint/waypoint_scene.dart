import 'package:riverpod/riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/magnet_item.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/waypoints_edit.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/pin/providers/pin_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/line_draft_items.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_items.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:vamos_cartographie/screens/map/objects/waypoint/providers/waypoint_item_provider.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

/// Le curseur posé sur le départ ou l'arrivée de la route prend sa place :
/// l'extrémité est masquée tant qu'il la recouvre.
bool cursorCovers<T extends MapObject>(Ref ref) => ref.watch(
  modeSlotProvider(
    searchResultMarkerSlot,
  ).select((c) => c?.anchor?.object is T),
);

/// La scène de l'édition du trip sans outil actif ([TripEditMode]) : la
/// route, ses étapes et leurs ancres, le curseur et la position de
/// l'utilisateur.
///
/// Les outils la reprennent sous ce qu'ils montrent ; sans outil
/// ([handles]), la fin de la route passe devant tout pour la glisser, et les
/// lignes montrent ce qui s'en saisit (voir [lineToolItems]).
SceneSpec tripEditScene(TripId tripId, {bool handles = false}) => SceneSpec(
  layers: [
    if (handles) ...[
      (ref, cam) => [
        if (!cursorCovers<MapTripEnd>(ref))
          ?ref.watch(tripEndItemProvider(tripId, cam))?.asHandle,
      ],
      (ref, cam) => lineToolItems(ref, tripId, cam, tool: false),
    ],
    (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    if (!handles)
      (ref, cam) => [
        if (!cursorCovers<MapTripEnd>(ref))
          ?ref.watch(tripEndItemProvider(tripId, cam)),
      ],
    (ref, cam) => [
      if (!cursorCovers<MapTripStart>(ref))
        ?ref.watch(tripOriginItemProvider(tripId, cam)),
    ],
    (ref, cam) => ref.watch(allPinItemProvider(tripId, cam)),
    (ref, cam) => ref.watch(allWaypointItemProvider(tripId, cam)),
    (ref, cam) => visibleWaypointAnchors(ref, tripId, cam),
    (ref, cam) => magnetItems(ref, tripId),
    // Les tracés non validés : on les voit sans être dans l'outil, donc on sait
    // ce qui reste à décider.
    (ref, cam) => sketchNodeItems(ref, tripId, cam),
    (ref, cam) => ref.watch(keptSketchItemsProvider((tripId, cam))),
    (ref, cam) => ref.watch(allSegmentItemProvider(tripId, cam)),
  ],
);
