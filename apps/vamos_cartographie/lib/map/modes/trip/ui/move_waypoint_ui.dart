import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/domain_features/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/waypoint/selected_waypoint_panel.dart';
import 'package:vamos_cartographie/map/ui/chrome/dock/edit_dock.dart';

/// Déplacement d'une étape : le panneau de l'étape, avec sa croix au-dessus
/// de son coin haut droit, qui ramène à la lecture du trip.
///
/// À l'ouverture, la caméra centre l'étape à l'écran (zoom inchangé).
class MoveWaypointUi extends ConsumerStatefulWidget {
  const MoveWaypointUi(this.mode, {super.key});

  final MoveWaypointMode mode;

  @override
  ConsumerState<MoveWaypointUi> createState() => _MoveWaypointUiState();
}

class _MoveWaypointUiState extends ConsumerState<MoveWaypointUi> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = ref
          .read(waypointProvider(widget.mode.tripId, widget.mode.waypointId))
          .position;
      ref
          .read(cameraDirectorProvider)
          .submit(
            CameraRequest(
              PanTo(position),
              // Un choix de l'utilisateur : passe même après qu'il a bougé la
              // carte.
              priority: CameraPriority.explicit,
            ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    void close() => ref.applyTransition(mode.closeTool);

    // Le même dock que les outils : le panneau de l'étape, et sa croix
    // au-dessus de son coin haut droit, qui ramène à la lecture du trip.
    return EditDock(
      panelKey: 'move-waypoint',
      panel: SelectedWaypointPanel(remove: mode.removeWaypoint()),
      onBack: close,
      onClose: close,
    );
  }
}
