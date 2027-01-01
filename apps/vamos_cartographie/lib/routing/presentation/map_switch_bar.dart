import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/icons/phosphor_icons.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// Les trois façons de trouver des voyages.
enum MapView {
  /// La carte qu'on promène : les voyages apparaissent à l'échelle de la vue.
  explore('/'),

  /// Des planches qu'on consulte, territoire par territoire, la bibliothèque
  /// dessous.
  atlas('/atlas'),

  /// Sans carte : des voyages proposés, par onglet.
  discover('/decouverte');

  const MapView(this.path);

  final String path;
}

/// La bascule entre l'Explorer, l'Atlas et la Découverte, en bas de l'écran.
///
/// Deux noms d'objets et non deux verbes voisins : ce qui distingue les deux
/// vues n'est pas qu'on explore d'un côté et pas de l'autre, c'est qui conduit
/// — la caméra, ou un territoire nommé.
///
/// Trois marque-pages, chacun de sa couleur, sans libellé : celui de la vue
/// courante dépasse des autres. Le nom reste dit au lecteur d'écran et par un
/// appui long.
///
/// La vue courante est **passée** et non lue du routeur : cette barre est
/// construite au fond de l'arbre de la carte, où l'état du routeur n'est pas
/// forcément à portée.
class MapSwitchBar extends StatelessWidget {
  const MapSwitchBar({super.key, required this.current});

  final MapView current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 3,
      children: [
        _Bookmark(
          view: MapView.explore,
          current: current,
          color: AppTokens.sage,
          icon: PhosphorIcons.mapTrifold,
          selectedIcon: PhosphorIconsFill.mapTrifold,
          label: l10n.commonExplore,
        ),
        _Bookmark(
          view: MapView.atlas,
          current: current,
          color: AppTokens.sky,
          icon: PhosphorIcons.globeStand,
          selectedIcon: PhosphorIconsFill.globeStand,
          label: l10n.navAtlas,
        ),
        _Bookmark(
          view: MapView.discover,
          current: current,
          color: AppTokens.coral,
          icon: PhosphorIcons.binoculars,
          selectedIcon: PhosphorIconsFill.binoculars,
          label: l10n.navDiscover,
        ),
      ],
    );
  }
}

class _Bookmark extends StatelessWidget {
  const _Bookmark({
    required this.view,
    required this.current,
    required this.color,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final MapView view;
  final MapView current;
  final Color color;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  static const _height = 48.0;

  /// Ce dont le marque-page de la vue courante dépasse des autres.
  static const _raise = 12.0;

  @override
  Widget build(BuildContext context) {
    final selected = view == current;
    // La couleur descend jusqu'au bord de l'écran, sous la barre de gestes ;
    // l'icône reste au-dessus.
    final inset = MediaQuery.paddingOf(context).bottom;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Tooltip(
          message: label,
          child: Material(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTokens.radiusM),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: selected ? null : () => context.go(view.path),
              child: Container(
                height: _height + (selected ? _raise : 0) + inset,
                padding: EdgeInsets.only(bottom: inset),
                alignment: Alignment.center,
                child: Icon(
                  selected ? selectedIcon : icon,
                  size: selected ? 30 : 26,
                  color: AppTokens.night,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
