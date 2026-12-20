import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/pin/pin_attachment.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/toolbox/tool_panel.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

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
    hint: context.l10n.waypointAdjustHint,
    secondary: ToolAction(
      icon: Icons.push_pin_outlined,
      label: context.l10n.waypointDetachToPin,
      onPressed: () {
        ref.applyTransition(deselect);
        waypointToPin(ref, context, waypoint.tripId, waypoint.id);
      },
    ),
    primary: ToolAction(
      icon: Icons.delete_outline,
      label: context.l10n.waypointDelete,
      destructive: true,
      confirmation: ToolConfirmation(
        title: context.l10n.waypointDeleteTitle,
        message: context.l10n.waypointDeleteMessage,
        confirmLabel: context.l10n.commonDelete,
      ),
      onPressed: () => ref.applyTransition(remove),
    ),
  );
}
