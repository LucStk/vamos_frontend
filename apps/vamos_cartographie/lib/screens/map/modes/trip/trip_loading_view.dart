import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/trip_route_items.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_loading_ui.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

ModeView tripLoadingView(TripLoadingMode m) => ModeView(
  scene: SceneSpec(
    layers: [
      (ref, cam) => ref.watch(allMobilityBadgeItemProvider(m.tripId, cam)),
      (ref, cam) => tripRouteItems(ref, m.tripId, cam),
    ],
  ),
  ui: () => TripLoadingUi(m),
);
