// scene_composition.dart
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/explore/ui/explore_menu.dart';
import 'package:vamos_cartographie/map/modes/explore/ui/explore_ui.dart';
import 'package:vamos_cartographie/map/modes/mode_view.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/search_result_item.dart';
import 'package:vamos_cartographie/map/objects/poi/providers/poi_items.dart';
import 'package:vamos_cartographie/map/objects/trip/providers/trips_layer.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';

ModeView exploreView(ExploreMode m) => ModeView(
  scene: SceneSpec(
    layers: [
      (ref, cam) => ref.watch(discoveredTripItemsProvider(cam)),
      (ref, cam) => ref.watch(poiItemsProvider(cam)),
      (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
      (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
      // La goutte du point pressé, sous son menu, tant qu'il est ouvert. La
      // position, elle, a déjà son marqueur.
      (ref, cam) => [
        if (exploreMenuOf(ref.watch(modeOverlayProvider))
            case (kind: ExploreMenuKind.point, :final at))
          SearchResultItem(object: const MapSearchResult(), worldPosition: at),
      ],
    ],
  ),
  ui: () => ExploreUi(m),
);
