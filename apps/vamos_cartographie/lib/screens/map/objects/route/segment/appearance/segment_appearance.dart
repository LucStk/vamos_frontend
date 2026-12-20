import 'dart:ui';

/// Apparence de base, indépendante de l'état visuel. Données pures, sans unité.
final class SegmentAppearance {
  const SegmentAppearance({
    required this.color,
    this.dash,
    this.ties = false,
    this.selection = false,
  });

  final Color color;

  /// [trait, vide, trait, vide...] en pixels écran. `null` = trait plein.
  final List<double>? dash;

  /// Des traverses en travers du trait : le dessin d'une voie ferrée.
  final bool ties;

  /// Une sélection : une bande fine et translucide, posée sous les calques
  /// qu'elle recouvre, et non un trait.
  final bool selection;

  static const fallback = SegmentAppearance(color: Color(0xFF9E9E9E));

  /// La route : une sélection grise sur les calques qu'elle parcourt, comme
  /// l'aura du jour sélectionné. Ce sont les calques, au-dessus, qui disent
  /// la mobilité.
  static const route = SegmentAppearance(
    color: Color(0x66757575),
    selection: true,
  );
}
