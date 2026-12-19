import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le sous-titre d'une fiche : ses chiffres ([values]) à la suite, séparés par
/// des points, puis la [mobility] principale (son icône et son nom). Rien si
/// tout manque.
///
/// Sous le titre, et non dans le contenu : ce sont les choses qu'on lit d'un
/// coup d'œil, la fiche à peine ouverte. Une seule ligne, comme le sous-titre
/// d'un morceau — c'est la même ligne, aux mêmes chiffres près.
class InfoDialogSubtitle extends StatelessWidget {
  const InfoDialogSubtitle({super.key, this.values = const [], this.mobility});

  /// Prêtes à lire (« Jour 3 », « 5 jours », « 12,4 km »).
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
            TextSpan(text: ' ${style.label(context.l10n)}'),
          ],
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
