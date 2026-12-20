// scene_composition.dart
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/place_origin/ui/place_origin_ui.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

SceneSpec placeExistingTripOriginScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    (ref, cam) => [?ref.watch(tripOriginItemProvider(tripId, cam))],
  ],
);
SceneSpec placeNewTripOriginScene() => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(tmpOriginItemProvider(cam))],
  ],
);

ModeView placeExistingTripOriginView(PlaceExistingTripOrigin m) => ModeView(
  scene: placeExistingTripOriginScene(m.tripId),
  ui: () => PlaceOriginUi(m),
);

ModeView placeNewTripOriginView(PlaceNewTripOrigin m) =>
    ModeView(scene: placeNewTripOriginScene(), ui: () => PlaceOriginUi(m));
