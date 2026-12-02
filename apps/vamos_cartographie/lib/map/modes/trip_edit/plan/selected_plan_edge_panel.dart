import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau d'une arête de plan désignée : la reprendre dans l'outil, ou
/// l'écarter.
class SelectedPlanEdgePanel extends ConsumerWidget {
  const SelectedPlanEdgePanel({
    super.key,
    required this.resume,
    required this.remove,
  });

  /// Ce que fait la reprise du tracé dans l'outil. Si cette arête n'est pas
  /// éditable telle quelle, la commande ne rend rien et l'on reste ici.
  final Transition resume;

  /// Ce que fait la suppression du plan (propre au mode qui affiche le
  /// panneau).
  final Transition remove;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToolPanel(
    hint: 'Tracé gardé, pas encore ajouté au voyage.',
    trailing: [
      ToolAction(
        icon: Icons.delete_outline,
        label: 'Supprimer le tracé',
        destructive: true,
        confirmation: const ToolConfirmation(
          title: 'Supprimer ce tracé ?',
          message: 'Il n’a pas été ajouté au voyage : la route ne change pas.',
          confirmLabel: 'Supprimer',
        ),
        onPressed: () => ref.applyTransition(remove),
      ),
    ],
    primary: ToolAction(
      icon: Icons.edit_outlined,
      label: 'Modifier le tracé',
      onPressed: () => ref.applyTransition(resume),
    ),
  );
}
