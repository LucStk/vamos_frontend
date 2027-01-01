import 'package:material_ui/material_ui.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_search_bar.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/map_style_button.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/active_poi_categories.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_button.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

class ExploreUi extends StatelessWidget {
  const ExploreUi(this.mode, {super.key});

  final ExploreMode mode;

  @override
  Widget build(BuildContext context) {
    // En haut, la barre du compte et de la recherche ; en bas, la bascule
    // Explorer | Atlas | Découverte.
    return Stack(
      children: [
        const ExploreSearchBar(),
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Le fond de carte, en bas à gauche, au-dessus de la barre ; à
              // sa suite, ce qu'on a choisi de montrer dans la recherche ; en
              // bas à droite, la position.
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const MapStyleButton(),
                    const Expanded(child: ActivePoiCategories()),
                    Material(
                      elevation: 4,
                      color: Theme.of(context).colorScheme.surface,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: const UserLocationButton(),
                    ),
                  ],
                ),
              ),
              const MapSwitchBar(current: MapView.explore),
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
