import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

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
/// La vue courante est **passée** et non lue du routeur : cette barre est
/// construite au fond de l'arbre de la carte, où l'état du routeur n'est pas
/// forcément à portée.
class MapSwitchBar extends StatelessWidget {
  const MapSwitchBar({super.key, required this.current});

  final MapView current;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 56,
      selectedIndex: current.index,
      onDestinationSelected: (chosen) {
        final wanted = MapView.values[chosen];
        if (wanted == current) return;
        context.go(wanted.path);
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.map_outlined),
          selectedIcon: const Icon(Icons.map),
          label: context.l10n.commonExplore,
        ),
        NavigationDestination(
          icon: const Icon(Icons.layers_outlined),
          selectedIcon: const Icon(Icons.layers),
          label: context.l10n.navAtlas,
        ),
        NavigationDestination(
          icon: const Icon(Icons.auto_awesome_outlined),
          selectedIcon: const Icon(Icons.auto_awesome),
          label: context.l10n.navDiscover,
        ),
      ],
    );
  }
}
