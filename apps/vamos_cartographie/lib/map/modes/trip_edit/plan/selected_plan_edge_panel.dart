import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/plan/plan_title_dialog.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau d'une arête de plan désignée : la reprendre dans l'outil, la
/// nommer, ou l'écarter.
///
/// Le nom compte dès qu'il y a plusieurs tracés : deux variantes du même
/// trajet se ressemblent vite sur la carte, et c'est lui qui dit laquelle on
/// regarde.
class SelectedPlanEdgePanel extends ConsumerWidget {
  const SelectedPlanEdgePanel({
    super.key,
    required this.edge,
    required this.resume,
    required this.remove,
    required this.rename,
  });

  final MapPlanEdge edge;

  /// Ce que fait la reprise du tracé dans l'outil.
  final Transition resume;

  /// Ce que fait la suppression de l'arête (propre au mode qui affiche le
  /// panneau).
  final Transition remove;

  /// Ce que fait le renommage, une fois le nom saisi.
  final Transition Function(String? title) rename;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref
        .watch(storedSketchesProvider(edge.tripId))
        .value
        ?.where((p) => p.id == edge.planId)
        .firstOrNull;
    final title = plan?.title;

    // Un plan à plusieurs arêtes a des branches : supprimer celle-ci peut en
    // détacher d'autres, qui s'en vont avec. On le dit avant, plutôt que de
    // le faire découvrir.
    final branched = (plan?.edges.length ?? 1) > 1;

    return ToolPanel(
      hint: title ?? 'Tracé gardé, pas encore ajouté au voyage.',
      trailing: [
        ToolAction(
          icon: Icons.delete_outline,
          label: 'Supprimer le tracé',
          destructive: true,
          confirmation: const ToolConfirmation(
            title: 'Supprimer ce tracé ?',
            message: branched
                ? 'Il n’a pas été ajouté au voyage : la route ne change '
                      'pas. Ce qui ne tenait à elle que par ce tracé sera '
                      'supprimé aussi.'
                : 'Il n’a pas été ajouté au voyage : la route ne change pas.',
            confirmLabel: 'Supprimer',
          ),
          onPressed: () => ref.applyTransition(remove),
        ),
      ],
      secondary: ToolAction(
        icon: Icons.label_outline,
        label: title == null ? 'Nommer' : 'Renommer',
        onPressed: () async {
          final chosen = await showPlanTitleDialog(context, current: title);
          // Dialog refermé : on ne touche à rien.
          if (chosen == null || !context.mounted) return;
          ref.applyTransition(rename(chosen));
        },
      ),
      primary: ToolAction(
        icon: Icons.edit_outlined,
        label: 'Modifier le tracé',
        onPressed: () => ref.applyTransition(resume),
      ),
    );
  }
}
