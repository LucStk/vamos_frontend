import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Libellés et couleurs des catégories renvoyées par le serveur. Une clé
/// inconnue s'affiche telle quelle : un nouveau type côté serveur ne casse rien.

String roadKindLabel(AppLocalizations l10n, String key) => switch (key) {
  'motorway' => l10n.roadMotorway,
  'trunk' => l10n.roadTrunk,
  'primary' => l10n.roadPrimary,
  'secondary' => l10n.roadSecondary,
  'tertiary' => l10n.roadTertiary,
  'local' => l10n.roadLocal,
  'service' => l10n.roadService,
  'track' => l10n.roadTrack,
  'mountain_bike' => l10n.roadMountainBike,
  'cycleway' => l10n.roadCycleway,
  'path' => l10n.roadPath,
  'steps' => l10n.roadSteps,
  'ferry' => l10n.roadFerry,
  'other' => l10n.roadOther,
  _ => key,
};

String surfaceLabel(AppLocalizations l10n, String key) => switch (key) {
  'paved_smooth' => l10n.surfacePavedSmooth,
  'paved' => l10n.surfacePaved,
  'paved_rough' => l10n.surfacePavedRough,
  'compacted' => l10n.surfaceCompacted,
  'dirt' => l10n.surfaceDirt,
  'gravel' => l10n.surfaceGravel,
  'path' => l10n.surfacePath,
  'impassable' => l10n.surfaceImpassable,
  'unknown' => l10n.surfaceUnknown,
  _ => key,
};

String cycleLabel(AppLocalizations l10n, String key) => switch (key) {
  'separated' => l10n.cycleSeparated,
  'lane' => l10n.cycleLane,
  'shared' => l10n.cycleShared,
  'none' => l10n.cycleNone,
  _ => key,
};

/// Couleur d'une catégorie : stable d'un affichage à l'autre.
Color shareColor(BuildContext context, String key) {
  final scheme = Theme.of(context).colorScheme;
  return switch (key) {
    // Aménagements favorables
    'cycleway' || 'separated' => Colors.green.shade600,
    'lane' => Colors.lightGreen.shade600,
    'shared' => Colors.amber.shade700,
    // Routes
    'motorway' || 'trunk' => Colors.red.shade600,
    'primary' => Colors.deepOrange.shade400,
    'secondary' => Colors.orange.shade500,
    'tertiary' => Colors.amber.shade600,
    'local' || 'service' => scheme.primary,
    // Chemins
    'track' || 'dirt' || 'gravel' || 'compacted' => Colors.brown.shade400,
    'mountain_bike' || 'path' || 'steps' => Colors.teal.shade600,
    // Revêtements
    'paved_smooth' || 'paved' => scheme.secondary,
    'paved_rough' => Colors.blueGrey.shade400,
    _ => scheme.outline,
  };
}
