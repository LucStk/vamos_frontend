import 'package:domain_core/domain_core.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/layers/search_layers.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/providers/poi_items.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

/// Vue d'un mode de la famille « édition du trip ».
///
/// Tous les modes de la famille renvoient la MÊME UI ([TripEditUi]) : Flutter
/// garde donc la boîte à outils d'un mode à l'autre (pas de recréation, les
/// animations continuent). Ce qui change avec le mode : la scène, le panneau
/// du dock, et ce que fait le choix d'un résultat de recherche.
///
/// Sous la scène du mode, ce que la recherche a demandé de montrer, comme en
/// exploration. Un point d'intérêt ne se touche que sans outil en main.
ModeView tripEditView(
  TripMode mode,
  SceneSpec scene, {
  DockPanel? Function(PanelSlots slots)? panel,
  Transition Function(WorldOffset point)? onSearchPicked,
}) => ModeView(
  scene: SceneSpec(
    layers: [
      ...scene.layers,
      (ref, cam) => mode is TripEditMode
          ? ref.watch(poiItemsProvider(cam))
          : ref.watch(untouchablePoiItemsProvider(cam)),
      (ref, cam) => ref.watch(editedTripBackdropProvider((mode.tripId, cam))),
    ],
    traits: scene.traits,
  ),
  ui: () =>
      TripEditUi(mode, panel: panel, onSearchPicked: onSearchPicked),
);
