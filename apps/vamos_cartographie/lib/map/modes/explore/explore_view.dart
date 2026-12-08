// scene_composition.dart
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/explore/ui/explore_point_menu.dart';
import 'package:vamos_cartographie/map/modes/explore/ui/explore_ui.dart';
import 'package:vamos_cartographie/map/modes/mode_view.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/search_result_item.dart';
import 'package:vamos_cartographie/map/objects/trip/providers/trips_layer.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';

ModeView exploreView(ExploreMode m) => ModeView(
  scene: SceneSpec(
    layers: [
      (ref, cam) => ref.watch(discoveredTripItemsProvider(cam)),
      (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
      (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
      // La goutte du point pressé, sous son menu, tant qu'il est ouvert.
      (ref, cam) => [
        if (explorePointMenuAt(ref.watch(modeOverlayProvider)) case final at?)
          SearchResultItem(object: const MapSearchResult(), worldPosition: at),
      ],
    ],
  ),
  ui: () => ExploreUi(m),
);
