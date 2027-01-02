// scene_composition.dart
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_ui.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/search_result_item.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/providers/poi_items.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/providers/trips_layer.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

ModeView exploreView(ExploreMode m) => ModeView(
  scene: SceneSpec(
    layers: [
      // Les voyages des utilisateurs, seulement si la recherche les a demandés.
      (ref, cam) => ref.watch(tripsShownProvider)
          ? ref.watch(discoveredTripItemsProvider(cam))
          : const [],
      (ref, cam) => ref.watch(poiItemsProvider(cam)),
      (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
      (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
      // La goutte du point pressé, ou du chemin touché, sous son menu, tant
      // qu'il est ouvert. La position, elle, a déjà son marqueur.
      (ref, cam) => [
        if (exploreMenuOf(ref.watch(modeOverlayProvider)) case (
          kind: ExploreMenuKind.point ||
              ExploreMenuKind.path ||
              ExploreMenuKind.route,
          :final at,
        ))
          SearchResultItem(object: const MapSearchResult(), worldPosition: at),
      ],
    ],
  ),
  ui: () => ExploreUi(m),
);
