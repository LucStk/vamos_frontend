import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

// map_item_style.dart — pas de Flutter
abstract interface class MapItemStyle {
  String label(AppLocalizations l10n);
  IconData get icon;
  int get colorValue; // int hex, pas Color
}
