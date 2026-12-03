import 'package:map_canvas/map_canvas.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:vamos_cartographie/map/objects/pin/providers/pin_item_provider.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_items.dart';
import 'package:vamos_cartographie/map/objects/route/route.dart';
import 'package:vamos_cartographie/map/objects/route/selection_handle/selection_handle_item.dart';
import 'package:vamos_cartographie/map/objects/route/selection_handle/selection_highlightItem.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/objects/waypoint/providers/waypoint_item_provider.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';

/// Viser une portion d'un tracé gardé : les plans, la route en dessous, et le
/// surlignage avec ses deux poignées par-dessus.
SceneSpec selectPlanScene(SelectPlanMode m) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(tripEndItemProvider(m.tripId, cam))],
    (ref, cam) => [?ref.watch(tripOriginItemProvider(m.tripId, cam))],
    (ref, cam) => ref.watch(allPinItemProvider(m.tripId, cam)),
    // Les étapes ne sont qu'un repère pendant qu'on vise.
    (ref, cam) => backgroundWaypointItems(ref, m.tripId, cam),
    (ref, cam) => planSelectionItems(ref, m, cam),
    (ref, cam) => storedPlanItems(ref, m.tripId, cam),
    (ref, cam) => ref.watch(allSegmentItemProvider(m.tripId, cam)),
  ],
);

/// Le surlignage de la portion visée et ses poignées, posés sur la polyligne
/// de l'arête.
///
/// Mêmes objets que pour la route : le geste est le même, seule la polyligne
/// change — c'est elle qui donne leur sens aux positions.
List<SceneItem> planSelectionItems(
  Ref ref,
  SelectPlanMode mode,
  MapCameraReader camera,
) {
  final selection = ref.watch(modeSlotProvider(planSelectionSlot));
  final polyline = planEdgePolyline(
    ref,
    MapPlanEdge(
      tripId: mode.tripId,
      planId: mode.planId,
      edgeId: mode.edgeId,
    ),
    camera,
  );
  if (selection == null || polyline == null) return const [];

  final slice = polyline.sliceBetween(selection.start, selection.end);

  return [
    // D'abord le surlignage : il est dessiné sous les poignées.
    if (slice.length >= 2)
      SelectionHighlightItem(
        object: SelectionHighlight(tripId: mode.tripId),
        points: slice,
      ),
    for (final id in HandleId.values)
      RouteHandleItem(
        object: SelectionHandle(tripId: mode.tripId, id: id),
        polyline: polyline,
        position: switch (id) {
          HandleId.a => selection.a,
          HandleId.b => selection.b,
        },
      ),
  ];
}
