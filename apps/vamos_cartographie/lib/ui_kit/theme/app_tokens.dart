import 'package:material_ui/material_ui.dart';

/// Valeurs de base du design de Vamos.
///
/// Pour changer l'identité visuelle de toute l'application, c'est ici
/// (et seulement ici) qu'il faut intervenir.
abstract final class AppTokens {
  // Couleurs relevées sur l'affiche de l'app (le marcheur devant la carte).
  static const Color night = Color(0xFF1C303D); // silhouette, titre
  static const Color rock = Color(0xFF4B646A); // rocher
  static const Color coral = Color(0xFFE6684E); // tracé de la route
  static const Color peach = Color(0xFFFDE1CA); // horizon
  static const Color cream = Color(0xFFFDEDD1); // plaine
  static const Color sky = Color(0xFFB7DCEC); // ciel
  static const Color sage = Color(0xFF7CAC94); // forêts
  static const Color meadow = Color(0xFFCDE2C7); // prairies

  /// Police de tous les textes.
  ///
  /// Doit correspondre au `family:` déclaré dans `pubspec.yaml`
  /// (section `flutter: fonts:`). Si la police n'y est pas déclarée,
  /// Flutter retombe silencieusement sur la police du système.
  static const String fontFamily = 'Montserrat';

  /// Police des grands titres, celle de « On the road » sur l'affiche. Elle
  /// n'a que des capitales : la réserver aux textes courts.
  static const String displayFontFamily = 'Staatliches';

  // Rayons de bordure. Ils reprennent ceux déjà utilisés dans l'app
  // (dialogues 16, feuille de formulaire 20, champs et boutons 12).
  static const double radiusS = 8;
  static const double radiusM = 12;
  static const double radiusL = 16;
  static const double radiusSheet = 20;
}
