import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/plan/selected_plan_edge_bar.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/selected_waypoint_panel.dart';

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
      panel: SelectedWaypointPanel(remove: mode.removeWaypoint(waypoint.id)),
    );
  }
  if (slots.selection case final MapPlanEdge edge) {
    return (
      key: ('plan', edge.edgeId),
      panel: Consumer(
        builder: (context, ref, _) => SelectedPlanEdgeBar(
          onDelete: () => ref.applyTransition(mode.removePlanEdge(edge)),
          onCancel: () => ref.applyTransition(mode.deselect),
        ),
      ),
    );
  }
  return null;
}
