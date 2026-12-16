import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/day/injection/run_note_providers.dart';
import 'package:vamos_cartographie/map/entities/common/elevation_chart.dart';
import 'package:vamos_cartographie/map/entities/day/sheet_pages/run_elevation.dart';

/// Le dénivelé et le profil d'altitude d'un morceau, calculés côté client
/// ([runElevationProvider]). Rien tant qu'ils manquent : chargement, échec ou
/// mobilité sans dénivelé utile.
class RunElevationSection extends ConsumerWidget {
  const RunElevationSection({
    super.key,
    required this.runKey,
    required this.color,
  });

  final RunKey runKey;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(runElevationProvider(runKey)).value;
    if (profile == null || !profile.isDrawable) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge;

    Widget figure(IconData icon, String label, double meters) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text('${meters.round()} m', style: style, semanticsLabel: label),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            figure(Icons.trending_up, 'Dénivelé positif', profile.ascentM),
            const SizedBox(width: 16),
            figure(Icons.trending_down, 'Dénivelé négatif', profile.descentM),
          ],
        ),
        const SizedBox(height: 8),
        ElevationChart(points: profile.points, color: color, height: 110),
      ],
    );
  }
}
