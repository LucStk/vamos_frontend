import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

/// UI de chargement d'un voyage : spinner centré pendant le chargement,
/// boutons « Réessayer » / « Retour » en cas d'échec.
class TripLoadingUi extends ConsumerWidget {
  const TripLoadingUi(this.mode, {super.key});
  final TripLoadingMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!mode.failed) return const SizedBox.shrink();

    final theme = Theme.of(context);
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
                Icon(Icons.cloud_off, color: theme.colorScheme.error),
                const SizedBox(height: 8),
                Text(
                  'Impossible de charger le voyage',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => ref.applyTransition(mode.toExplore),
                      child: const Text('Retour'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => ref.applyTransition(mode.retry),
                      child: const Text('Réessayer'),
                    ),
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
