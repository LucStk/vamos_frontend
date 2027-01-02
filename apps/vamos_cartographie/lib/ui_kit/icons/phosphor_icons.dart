import 'package:material_ui/material_ui.dart';

/// Les icônes de phosphoricons.com utilisées par l'app (version 2.1.2, MIT).
///
/// Les polices sont embarquées : le paquet `phosphor_flutter` hérite
/// d'`IconData`, devenue `final`, et ne compile plus.
///
/// Pour en ajouter une : reprendre son code dans le `style.css` du paquet npm
/// `@phosphor-icons/web`. Il est le même dans les deux styles. Garder des
/// `const` : la version publiée n'embarque que les icônes citées ici.
abstract final class PhosphorIcons {
  static const binoculars = IconData(0xea64, fontFamily: 'Phosphor');
  static const globeStand = IconData(0xe290, fontFamily: 'Phosphor');
  static const house = IconData(0xe2c2, fontFamily: 'Phosphor');
  static const mapTrifold = IconData(0xe31a, fontFamily: 'Phosphor');
}

/// Les mêmes, pleines.
abstract final class PhosphorIconsFill {
  static const binoculars = IconData(0xea64, fontFamily: 'PhosphorFill');
  static const globeStand = IconData(0xe290, fontFamily: 'PhosphorFill');
  static const house = IconData(0xe2c2, fontFamily: 'PhosphorFill');
  static const mapTrifold = IconData(0xe31a, fontFamily: 'PhosphorFill');
}
