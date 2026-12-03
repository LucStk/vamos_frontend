import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de réconciliation plan / réalité.
///
/// Affiche la distance de route que la trace GPS couvre et propose :
/// - **Remplacer** la portion correspondante par la trace GPS ;
/// - **Ajouter à la fin** (comportement historique).
@Dependencies([modeSelection, ModeMachine])
class GpsReconciliationPanel extends ConsumerWidget {
  const GpsReconciliationPanel(this.mode, {super.key});

  final GpsReconciliationMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La trace est en route vers le serveur : plus rien à toucher d'ici sa
    // réponse.
    if (ref.watch(modeBusyProvider)) {
      return const WaitingPanel('Enregistrement de la trace…');
    }

    final trace = ref.watch(modeSlotProvider(gpsTraceSlot));
    final pointCount = trace?.length ?? 0;

    return ToolPanel(
      error: mode.failure?.message,
      hint: 'La trace GPS ($pointCount pts) recouvre une portion '
          'de votre itinéraire.',
      trailing: [
        ToolAction(
          icon: Icons.arrow_back,
          label: 'Retour',
          onPressed: () => ref.applyTransition(mode.back),
        ),
      ],
      secondary: ToolAction(
        icon: Icons.add_road,
        label: 'Ajouter à la fin',
        onPressed: () => ref.applyTransition(mode.confirmAppend()),
      ),
      primary: ToolAction(
        icon: Icons.swap_horiz,
        label: 'Remplacer',
        onPressed: () => ref.applyTransition(mode.confirmReplace()),
      ),
    );
  }
}
