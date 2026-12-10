import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/pin/pin_attachment.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de l'étape sélectionnée en édition : la détacher de la route, ou
/// la supprimer.
class SelectedWaypointPanel extends ConsumerWidget {
  const SelectedWaypointPanel({
    super.key,
    required this.waypoint,
    required this.remove,
    required this.deselect,
  });

  final MapWaypoint waypoint;

  /// Ce que fait la suppression de l'étape (propre au mode qui affiche le
  /// panneau).
  final Transition remove;

  /// Ferme le panneau : l'étape devenue pin n'est plus là.
  final Transition deselect;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToolPanel(
    hint: 'Glissez l’étape ou son ancre pour l’ajuster.',
    secondary: ToolAction(
      icon: Icons.push_pin_outlined,
      label: 'Détacher en pin',
      onPressed: () {
        ref.applyTransition(deselect);
        waypointToPin(ref, context, waypoint.tripId, waypoint.id);
      },
    ),
    primary: ToolAction(
      icon: Icons.delete_outline,
      label: 'Supprimer l’étape',
      destructive: true,
      confirmation: const ToolConfirmation(
        title: 'Supprimer cette étape ?',
        message: 'Elle disparaît du voyage, ainsi que sa halte éventuelle.',
        confirmLabel: 'Supprimer',
      ),
      onPressed: () => ref.applyTransition(remove),
    ),
  );
}
