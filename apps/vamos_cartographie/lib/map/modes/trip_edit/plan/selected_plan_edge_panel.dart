import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau d'une arête de plan désignée : pour l'instant, l'écarter.
///
/// La reprendre dans l'outil viendra avec le rechargement — un tracé édite une
/// arête, il faut donc savoir la rendre au tampon d'édition.
class SelectedPlanEdgePanel extends ConsumerWidget {
  const SelectedPlanEdgePanel({super.key, required this.remove});

  /// Ce que fait la suppression du plan (propre au mode qui affiche le
  /// panneau).
  final Transition remove;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToolPanel(
    hint: 'Tracé gardé, pas encore ajouté au voyage.',
    primary: ToolAction(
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
  );
}
