import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/plan/selected_plan_edge_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/trip_edit_ui.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/selected_waypoint_panel.dart';

/// Panneau du mode d'édition sans outil actif.
///
/// Seul panneau de la famille à ne pas être décidé par le mode : c'est ce que
/// l'utilisateur désigne qui décide. Le curseur passe devant la sélection —
/// poser un curseur abandonne d'ailleurs la sélection d'étape. Rien de
/// désigné : pas de panneau, le dock n'a que sa flèche retour.
DockPanel? tripEditPanel(TripEditMode mode, PanelSlots slots) {
  if (slots.cursor case final cursor?) {
    return (
      // Libre ou accroché à la route : deux panneaux différents.
      key: ('cursor', cursor.anchor == null ? 'free' : 'route'),
      panel: CursorPanel(
        tripId: mode.tripId,
        cursor: cursor,
        canTrace: true,
        canCreateWaypoint: true,
        sketchTrace: true,
        showClear: false, // la croix du dock s'en charge
      ),
    );
  }
  if (slots.selection case final MapWaypoint waypoint) {
    return (
      key: ('waypoint', waypoint.id),
      panel: SelectedWaypointPanel(remove: mode.removeWaypoint(waypoint.id)),
    );
  }
  if (slots.selection case final MapPlanEdge edge) {
    return (
      key: ('plan', edge.edgeId),
      panel: SelectedPlanEdgePanel(
        edge: edge,
        resume: SketchEdition.resume(edge),
        remove: mode.removePlan(edge),
        rename: (title) => mode.renamePlan(edge, title),
      ),
    );
  }
  return null;
}
