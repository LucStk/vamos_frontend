import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_recording_mode.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:vamos_cartographie/app_services/user_location/user_location_domain.dart';
import 'package:vamos_cartographie/app_services/user_location/user_location_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

part 'gps_location_feed.g.dart';

/// Écoute la position GPS et pousse chaque nouveau point dans le mode
/// [GpsRecordingMode] via une transition.
///
/// Auto-dispose : le flux s'arrête quand le panneau GPS est démonté.
@riverpod
void gpsLocationFeed(Ref ref) {
  // Démarre la localisation.
  final locationNotifier = ref.read(userLocationProvider.notifier);
  locationNotifier.start();

  // Arrête la localisation quand le provider est détruit.
  ref.onDispose(() {
    locationNotifier.stop();
  });

  // Écoute les changements de position.
  ref.listen(userLocationProvider, (prev, next) {
    if (next is! UserPositionActive) return;
    // Évite les doublons : la même position exacte n'est pas ajoutée.
    if (prev is UserPositionActive && prev.position == next.position) return;

    final machine = ref.read(appModeMachineProvider.notifier);
    final mode = machine.state.mode;
    if (mode is GpsRecordingMode) {
      machine.applyTransition(mode.addPoint(next.position));
    }
  });
}
