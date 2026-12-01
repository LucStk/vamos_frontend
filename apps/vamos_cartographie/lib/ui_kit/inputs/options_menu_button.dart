import 'package:material_ui/material_ui.dart';

/// La forme du panneau d'un menu d'options : bien arrondi. Partagée, pour que
/// tous les menus de l'application s'ouvrent sur la même boîte.
const optionsMenuShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(22)),
);

/// L'ouverture d'un panneau de menu : courte, et qui ralentit en arrivant.
final optionsMenuAnimation = AnimationStyle(
  duration: const Duration(milliseconds: 180),
  curve: Curves.easeOutCubic,
);

/// Les trois points d'un menu d'options, et le panneau qu'ils ouvrent.
///
/// Un seul endroit pour la forme du panneau : bien arrondi, ouvert par une
/// animation, et décalé du bord de l'écran — un menu collé au bord se lit mal
/// et se touche mal.
class OptionsMenuButton extends StatelessWidget {
  const OptionsMenuButton({
    super.key,
    required this.itemBuilder,
    required this.tooltip,
    this.iconSize = 20,
    this.iconColor,
  });

  final List<PopupMenuEntry<void>> Function(BuildContext context) itemBuilder;
  final String tooltip;
  final double iconSize;
  final Color? iconColor;

  /// En plus des 8 pixels que Flutter garde déjà entre le panneau et le bord
  /// de l'écran : avec eux seuls, le panneau le touche presque.
  static const _fromEdge = 8.0;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
    icon: Icon(Icons.more_vert, size: iconSize, color: iconColor),
    tooltip: tooltip,
    iconSize: iconSize,
    padding: EdgeInsets.zero,
    // Vers la gauche pour s'écarter du bord, vers le bas pour dégager le
    // bouton qui l'a ouvert.
    offset: Offset(-_fromEdge, iconSize + 8),
    clipBehavior: Clip.antiAlias,
    shape: optionsMenuShape,
    popUpAnimationStyle: optionsMenuAnimation,
    itemBuilder: itemBuilder,
  );
}

/// Une entrée de menu d'options, au gabarit du dépôt : dense, icône à gauche.
PopupMenuEntry<void> optionsMenuItem({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
  Color? color,
}) => PopupMenuItem<void>(
  onTap: onTap,
  child: ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: color),
    title: Text(label, style: color == null ? null : TextStyle(color: color)),
  ),
);
