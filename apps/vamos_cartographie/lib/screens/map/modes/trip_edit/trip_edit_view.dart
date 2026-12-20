import 'package:domain_core/domain_core.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

/// Vue d'un mode de la famille « édition du trip ».
///
/// Tous les modes de la famille renvoient la MÊME UI ([TripEditUi]) : Flutter
/// garde donc la boîte à outils d'un mode à l'autre (pas de recréation, les
/// animations continuent). Ce qui change avec le mode : la scène, le panneau
/// du dock, et ce que fait le choix d'un résultat de recherche.
ModeView tripEditView(
  TripMode mode,
  SceneSpec scene, {
  DockPanel? Function(PanelSlots slots)? panel,
  Transition Function(WorldOffset point)? onSearchPicked,
}) => ModeView(
  scene: scene,
  ui: () =>
      TripEditUi(mode, panel: panel, onSearchPicked: onSearchPicked),
);
