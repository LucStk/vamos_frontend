import 'package:material_ui/material_ui.dart';
import 'package:map_engine/map_engine.dart';

import 'package:vamos_cartographie/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

class ExploreUi extends StatelessWidget {
  const ExploreUi(this.mode, {super.key});

  final ExploreMode mode;

  @override
  Widget build(BuildContext context) {
    // La recherche et le compte passent par les deux boutons en haut à gauche
    // (`SearchTopSheet`) ; en bas, la bascule Explorer | Atlas.
    final bar = Theme.of(context).colorScheme.surfaceContainer;

    return Stack(
      children: [
        SearchTopSheet(),
        Align(
          alignment: Alignment.bottomCenter,
          // Translucide : la carte continue sous la barre, jusqu'au bas de
          // l'écran, au lieu de s'arrêter net au-dessus d'elle.
          child: NavigationBarTheme(
            data: NavigationBarTheme.of(
              context,
            ).copyWith(backgroundColor: bar.withValues(alpha: 0.88)),
            child: const MapSwitchBar(current: MapView.explore),
          ),
        ),
      ],
    );
  }
}
