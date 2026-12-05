import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/explore/ui/trip_cards.dart';
import 'package:vamos_cartographie/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

@Dependencies([modeSelection, ModeMachine])
class ExploreUi extends ConsumerWidget {
  const ExploreUi(this.mode, {super.key});

  final ExploreMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La recherche et le compte passent par les deux boutons en haut à gauche
    // (`SearchTopSheet`) ; le bas de l'écran est au panneau des voyages.
    //
    // La bascule Explorer | Atlas se glisse sous ce panneau, et disparaît dès
    // qu'un voyage est en avant : à partir de là le panneau monte jusqu'aux
    // trois quarts de l'écran et lui prendrait la place, et on ne change pas
    // de mode pendant qu'on lit une fiche.
    final reading = ref.watch(modeSelectionProvider) is MapTrip;

    return Stack(
      children: [
        SearchTopSheet(),
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TripCards(),
              if (!reading) const MapSwitchBar(current: MapView.explore),
            ],
          ),
        ),
      ],
    );
  }
}
