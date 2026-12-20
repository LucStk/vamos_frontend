import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

// import 'package:vamos_cartographie/screens/map/mode_machine/mode_scope.dart';

@Dependencies([modeSelection, ModeMachine])
class TripEditMenus extends ConsumerWidget {
  const TripEditMenus(this.mode, {super.key});
  final TripReadyMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // OverlayMenu<MapTripStart>(
        //   builder: (_, hit) => TripOriginMenuWidget(
        //     prependRoute: () => apply(SketchPrepend.start(tripId, hit)),
        //   ),
        // ),
        // OverlayMenu<MapTripEnd>(
        //   builder: (_, hit) => TripEndMenuWidget(
        //     extendRoute: () => apply(SketchExtend.start(tripId, hit)),
        //   ),
        // ),

        // OverlayMenu<MapSection>(
        //   builder: (_, _) => SectionMenuWidget(
        //     createFrom: () {},
        //     drawFrom: () {},
        //     move: () {},
        //     delete: () => ref.applyTransition(mode.deleteTripRoute()),
        //   ),
        // ),
      ],
    );
  }
}
