import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

/// UI de chargement d'un voyage : spinner centré pendant le chargement,
/// boutons « Réessayer » / « Retour » en cas d'échec. Un voyage supprimé par
/// son auteur le dit, sans « Réessayer » : il ne reviendra pas.
class TripLoadingUi extends ConsumerWidget {
  const TripLoadingUi(this.mode, {super.key});
  final TripLoadingMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!mode.failed) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final deletedTitle = mode.deletedTitle;
    final deleted = deletedTitle != null;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 48),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  deleted ? Icons.delete_outline : Icons.cloud_off,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 8),
                Text(
                  switch (deletedTitle) {
                    null => 'Impossible de charger le voyage',
                    '' => 'Ce voyage a été supprimé par son auteur',
                    final title => '« $title » a été supprimé par son auteur',
                  },
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => ref.applyTransition(mode.toExplore),
                      child: const Text('Retour'),
                    ),
                    if (!deleted) ...[
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => ref.applyTransition(mode.retry),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
