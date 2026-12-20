// On passe en StatefulConsumerWidget pour pouvoir stocker l'état "isAtMin"
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/recent_trips_provider.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_view.dart';
import 'package:vamos_cartographie/screens/map/modes/toolbox_entrance.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_ui.dart';

@Dependencies([ModeMachine])
class ModeUi extends ConsumerWidget {
  const ModeUi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(mapModeProvider);

    // Entrer dans un voyage le fait entrer dans les « récents » du panneau de
    // compte. Ici parce que c'est le seul endroit qui voit tous les chemins
    // d'ouverture (clic sur la carte, profil, favoris, récents) ; le voyage
    // est déjà chargé à ce stade (`ResolveTripEntry`), donc son titre est là.
    ref.listen(mapModeProvider, (previous, next) {
      if (next is! TripMode) return;
      // Édition, outil, panneau : on reste dans le même voyage.
      if (previous is TripMode && previous.tripId == next.tripId) return;

      ref
          .read(recentTripsProvider.notifier)
          .remember(
            next.tripId,
            ref.read(tripProvider(next.tripId))?.title ?? '',
          );
    });

    // La boîte à outils de l'édition glisse depuis le bord droit en entrant,
    // et y repart en sortant ; d'une UI à l'autre hors d'elle, rien ne
    // bouge : elles gardent la même clé.
    final ui = viewFor(mode).ui();
    return AnimatedSwitcher(
      duration: ToolboxEntrance.duration,
      layoutBuilder: _layout,
      transitionBuilder: _transition,
      child: KeyedSubtree(key: ValueKey(ui is TripEditUi), child: ui),
    );
  }

  static Widget _layout(Widget? current, List<Widget> previous) =>
      Stack(children: [...previous, ?current]);

  static Widget _transition(Widget child, Animation<double> animation) =>
      ToolboxEntrance(
        animation: animation,
        toolbox: child.key == const ValueKey(true),
        child: child,
      );
}
