import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/selected_waypoint_panel.dart';

/// Panneau du mode d'édition sans outil actif.
///
/// Seul panneau de la famille à ne pas être décidé par le mode : c'est ce que
/// l'utilisateur désigne qui décide. Le curseur, lui, n'a pas de panneau mais
/// son menu, au-dessus de lui (`TripEditUi`). Rien de désigné : pas de
/// panneau, le dock n'a que sa flèche retour.
DockPanel? tripEditPanel(TripEditMode mode, PanelSlots slots) {
  if (slots.selection case final MapWaypoint waypoint) {
    return (
      key: ('waypoint', waypoint.id),
      panel: SelectedWaypointPanel(
        waypoint: waypoint,
        remove: mode.removeWaypoint(waypoint.id),
        deselect: mode.deselect,
      ),
    );
  }
  return null;
}
