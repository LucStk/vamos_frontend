import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';

/// Les chiffres d'une fiche, à droite de son titre dans l'en-tête : une
/// [values] par ligne, la [mobility] principale (son icône et son nom) sur la
/// dernière. Rien si tout manque.
///
/// Dans l'en-tête, et non dans le contenu : ce sont les choses qu'on lit d'un
/// coup d'œil, la fiche à peine ouverte. Empilées plutôt qu'à la suite : le
/// titre garde ainsi sa place sur la ligne.
class InfoDialogMetrics extends StatelessWidget {
  const InfoDialogMetrics({super.key, this.values = const [], this.mobility});

  /// Prêtes à lire (« 5 jours », « 12,4 km »), une par ligne.
  final List<String> values;

  /// La plus présente des mobilités ; null quand il n'y en a pas.
  final MobilityType? mobility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = mobility?.display;
    if (values.isEmpty && style == null) return const SizedBox.shrink();

    final textStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // La mobilité qualifie le dernier chiffre (« 320 km · Vélo ») : elle
    // partage sa ligne, ou tient la sienne s'il n'y a aucun chiffre.
    final last = values.length - 1;

    Widget line(String? value, {bool withMobility = false}) => Text.rich(
      TextSpan(
        children: [
          if (value != null) TextSpan(text: value),
          if (withMobility && style != null) ...[
            if (value != null) const TextSpan(text: ' · '),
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
      style: textStyle,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, value) in values.indexed)
          line(value, withMobility: i == last),
        if (values.isEmpty) line(null, withMobility: true),
      ],
    );
  }
}
