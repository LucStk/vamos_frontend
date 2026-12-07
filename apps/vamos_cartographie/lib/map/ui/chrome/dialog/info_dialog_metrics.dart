import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';

/// Les chiffres d'une fiche, à droite de son titre dans l'en-tête : des
/// [values] déjà mises en forme, puis la [mobility] principale (son icône et
/// son nom). Rien si tout manque.
///
/// Dans l'en-tête, et non dans le contenu : ce sont les trois choses qu'on
/// lit d'un coup d'œil, la fiche à peine ouverte.
class InfoDialogMetrics extends StatelessWidget {
  const InfoDialogMetrics({super.key, this.values = const [], this.mobility});

  /// Prêtes à lire (« 5 jours », « 12,4 km »), séparées par des points.
  final List<String> values;

  /// La plus présente des mobilités ; null quand il n'y en a pas.
  final MobilityType? mobility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = mobility?.display;
    if (values.isEmpty && style == null) return const SizedBox.shrink();

    return Text.rich(
      TextSpan(
        children: [
          if (values.isNotEmpty) TextSpan(text: values.join(' · ')),
          if (style != null) ...[
            if (values.isNotEmpty) const TextSpan(text: ' · '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(style.icon, size: 15, color: style.color),
            ),
            TextSpan(text: ' ${style.label}'),
          ],
        ],
      ),
      textAlign: TextAlign.end,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
