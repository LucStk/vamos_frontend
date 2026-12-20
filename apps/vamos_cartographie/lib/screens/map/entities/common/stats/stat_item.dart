import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Une statistique affichable : tuile dans la page compacte, ligne dans la
/// page dépliée. Chaque entité n'a qu'à fournir sa liste de [StatItem].
class StatItem {
  const StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

/// 850 m, 4.2 km, 37 km.
String formatDistance(AppLocalizations l10n, double? meters) {
  if (meters == null) return '—';
  if (meters < 1000) return l10n.meters(meters);
  final km = meters / 1000;
  return l10n.kilometers(km, fractionDigits: km < 10 ? 1 : 0);
}
