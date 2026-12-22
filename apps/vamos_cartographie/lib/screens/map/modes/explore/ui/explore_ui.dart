import 'package:material_ui/material_ui.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/map_style_button.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/active_poi_categories.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

class ExploreUi extends StatelessWidget {
  const ExploreUi(this.mode, {super.key});

  final ExploreMode mode;

  @override
  Widget build(BuildContext context) {
    // Le compte en haut à gauche, la recherche et la position en haut à droite
    // (`SearchTopSheet`) ; en bas, la bascule Explorer | Atlas.
    final bar = Theme.of(context).colorScheme.surfaceContainer;

    return Stack(
      children: [
        SearchTopSheet(),
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Le fond de carte, en bas à gauche, au-dessus de la barre. Le
              // message des points d'intérêt flotte à côté de lui, moins haut
              // que lui : il apparaît sans le déplacer.
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  spacing: 12,
                  children: [
                    MapStyleButton(),
                    Flexible(child: PoiStatus()),
                  ],
                ),
              ),
              // Dessous, les points d'intérêt choisis dans la recherche.
              const ActivePoiCategories(),
              // Translucide : la carte continue sous la barre, jusqu'au bas de
              // l'écran, au lieu de s'arrêter net au-dessus d'elle.
              // Sans le haut de la zone sûre : la `NavigationBar` a son propre
              // `SafeArea`, qui ajouterait au-dessus d'elle la hauteur de la
              // barre d'état (une bande grise sur la carte). Le `Scaffold` de
              // l'Atlas fait de même pour son `bottomNavigationBar`.
              MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: NavigationBarTheme(
                  data: NavigationBarTheme.of(
                    context,
                  ).copyWith(backgroundColor: bar.withValues(alpha: 0.88)),
                  child: const MapSwitchBar(current: MapView.explore),
                ),
              ),
            ],
          ),
        ),
        // Le menu d'un point pressé ou de la position, posé sur la carte : en
        // dernier, pour passer au-dessus de la barre s'il est tout en bas.
        const ExploreMenu(),
      ],
    );
  }
}
