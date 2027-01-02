import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/icons/phosphor_icons.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// Les onglets du bas, dans l'ordre de la barre.
enum MapView {
  /// Ses propres voyages.
  home('/home'),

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

/// La bascule entre Home, l'Explorer, l'Atlas et la Découverte, en bas de l'écran.
///
/// Pour l'Explorer et l'Atlas, deux noms d'objets et non deux verbes voisins :
/// ce qui distingue ces vues n'est pas qu'on explore d'un côté et pas de l'autre, c'est qui conduit
/// — la caméra, ou un territoire nommé.
///
/// Des marque-pages, chacun de sa couleur, sans libellé : celui de la vue
/// courante dépasse des autres. Le nom reste dit au lecteur d'écran et par un
/// appui long.
///
/// La vue courante est **passée** et non lue du routeur : cette barre est
/// construite au fond de l'arbre de la carte, où l'état du routeur n'est pas
/// forcément à portée.
class MapSwitchBar extends StatefulWidget {
  const MapSwitchBar({super.key, required this.current});

  final MapView current;

  /// Hauteur, hors barre de gestes, tenue fixe pendant l'animation : sinon
  /// la page au-dessus changerait de taille à chaque image.
  static const height = _Bookmark.height + _Bookmark.raise;

  @override
  State<MapSwitchBar> createState() => _MapSwitchBarState();
}

/// Chaque vue a sa propre barre, et l'une remplace l'autre d'un coup : pour que
/// le marque-page semble se lever, la barre qui apparaît part de l'état de
/// celle qu'elle remplace.
class _MapSwitchBarState extends State<MapSwitchBar> {
  /// La vue quittée par un appui, d'où part la barre de la suivante.
  static MapView? _left;

  late MapView _from;

  /// Change à chaque arrivée sur la vue, pour rejouer l'animation.
  int _arrivals = 0;

  late final _routes = GoRouter.of(context).routerDelegate;

  @override
  void initState() {
    super.initState();
    _from = _left ?? widget.current;
    _left = null;
    _routes.addListener(_onRoute);
  }

  /// Une barre reste montée sous les autres pages : c'est la route qui dit
  /// que sa vue réapparaît.
  void _onRoute() {
    final left = _left;
    if (left == null) return;
    if (_routes.currentConfiguration.uri.path != widget.current.path) return;
    _left = null;
    setState(() {
      _from = left;
      _arrivals++;
    });
  }

  @override
  void dispose() {
    _routes.removeListener(_onRoute);
    super.dispose();
  }

  void _open(MapView view) {
    if (view == widget.current) return;
    _left = widget.current;
    context.go(view.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget bookmark(
      MapView view, {
      required Color color,
      required IconData icon,
      required IconData selectedIcon,
      required String label,
    }) => _Bookmark(
      key: ValueKey((view, _arrivals)),
      raised: view == widget.current,
      wasRaised: view == _from,
      onTap: () => _open(view),
      color: color,
      icon: icon,
      selectedIcon: selectedIcon,
      label: label,
    );

    return SizedBox(
      height: MapSwitchBar.height + MediaQuery.paddingOf(context).bottom,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 3,
        children: [
          bookmark(
            MapView.home,
            color: AppTokens.peach,
            icon: PhosphorIcons.house,
            selectedIcon: PhosphorIconsFill.house,
            label: l10n.navHome,
          ),
          bookmark(
            MapView.explore,
            color: AppTokens.sage,
            icon: PhosphorIcons.mapTrifold,
            selectedIcon: PhosphorIconsFill.mapTrifold,
            label: l10n.commonExplore,
          ),
          bookmark(
            MapView.atlas,
            color: AppTokens.sky,
            icon: PhosphorIcons.globeStand,
            selectedIcon: PhosphorIconsFill.globeStand,
            label: l10n.navAtlas,
          ),
          bookmark(
            MapView.discover,
            color: AppTokens.coral,
            icon: PhosphorIcons.binoculars,
            selectedIcon: PhosphorIconsFill.binoculars,
            label: l10n.navDiscover,
          ),
        ],
      ),
    );
  }
}

class _Bookmark extends StatelessWidget {
  const _Bookmark({
    super.key,
    required this.raised,
    required this.wasRaised,
    required this.onTap,
    required this.color,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final bool raised;

  /// L'état d'où part l'animation, à l'arrivée sur la vue.
  final bool wasRaised;
  final VoidCallback onTap;
  final Color color;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  static const height = 36.0;

  /// Ce dont le marque-page de la vue courante dépasse des autres.
  static const raise = 8.0;

  @override
  Widget build(BuildContext context) {
    // La couleur descend jusqu'au bord de l'écran, sous la barre de gestes ;
    // l'icône reste au-dessus.
    final inset = MediaQuery.paddingOf(context).bottom;

    return Expanded(
      child: Semantics(
        button: true,
        selected: raised,
        child: Tooltip(
          message: label,
          child: Material(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTokens.radiusM),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: TweenAnimationBuilder(
                tween: Tween<double>(
                  begin: wasRaised ? 1 : 0,
                  end: raised ? 1 : 0,
                ),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                builder: (_, t, _) => Container(
                  height: height + raise * t + inset,
                  padding: EdgeInsets.only(bottom: inset),
                  alignment: Alignment.center,
                  child: Icon(
                    raised ? selectedIcon : icon,
                    size: 22 + 4 * t,
                    color: AppTokens.night,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
