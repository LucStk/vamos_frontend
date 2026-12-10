import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_elevation.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_ways.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau du crayon : il n'en a que pendant un calcul, pour l'annuler. Le
/// reste se fait sur la carte et dans la barre d'outils.
///
/// Les deux états de l'outil « Tracer » partagent la même clé de dock : on
/// passe de l'un à l'autre sans fondu.
@Dependencies([modeSelection, ModeMachine])
class SketchEditionPanel extends ConsumerWidget {
  const SketchEditionPanel(this.mode, {super.key});

  final SketchEdition mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(modeBusyProvider) ? _waiting(ref) : const SizedBox.shrink();
}

/// Itinéraire prévisualisé : le valider, le supprimer, revenir au tracé, ou
/// en demander un autre avec une autre mobilité.
@Dependencies([modeSelection, ModeMachine])
class SketchPreviewPanel extends ConsumerWidget {
  const SketchPreviewPanel(this.mode, {super.key});

  final SketchPreviewing mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(modeBusyProvider)) return _waiting(ref);

    final mobilityType = ref.watch(sketchMobilityTypeProvider);
    final panel = ToolPanel(
      error: mode.error?.message,
      settings: [
        MobilityTypeMenu(
          selected: mobilityType,
          onChanged: (type) => ref.applyTransition(
            editingPlan(mode.tripId, (s) => s.chooseMobility(type)),
          ),
        ),
      ],
      trailing: [
        ToolAction(
          icon: Icons.refresh,
          label: 'Recalculer',
          onPressed: () => ref.applyTransition(mode.recalculate(mobilityType)),
        ),
        ToolAction(
          icon: Icons.delete_outline,
          label: 'Supprimer l’itinéraire',
          destructive: true,
          onPressed: () => ref.applyTransition(mode.delete()),
        ),
      ],
      secondary: ToolAction(
        icon: Icons.edit_outlined,
        label: 'Modifier le tracé',
        onPressed: () => ref.applyTransition(mode.backToSketch()),
      ),
      primary: ToolAction(
        icon: Icons.check,
        label: 'Ajouter',
        onPressed: () => ref.applyTransition(mode.commit()),
      ),
    );

    // Le profil d'élévation et le type de route, en bas du panneau.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel,
        SketchElevation(
          tripId: mode.tripId,
          proposalId: mode.preview.proposalId,
          mobility: mobilityType,
        ),
        SketchWays(
          tripId: mode.tripId,
          proposalId: mode.preview.proposalId,
          mobility: mobilityType,
        ),
      ],
    );
  }
}

/// Panneau du calcul en cours : rien à faire, sinon annuler.
///
/// Annuler lève l'attente : celui qui a lancé le calcul ne reconnaîtra plus
/// son jeton et ignorera sa réponse. On reste où l'on est, avec son tracé.
Widget _waiting(WidgetRef ref) => WaitingPanel(
  'Calcul de l’itinéraire…',
  onCancel: () => ref.applyTransition(Transition.stay().cancelling()),
);
