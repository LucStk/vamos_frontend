import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

/// Vrai quand la carte doit rester dégagée (ni recherche, ni zoom, ni
/// localisation) : la lecture d'un voyage montre la fiche d'un jour, d'un de
/// ses morceaux (par son jour, ou par sa section de mobilité sur un voyage
/// sans jours) ou d'un waypoint.
///
/// Écrit à la main (pas de génération) : sans `build_runner`.
final tripDialogHidesChromeProvider = Provider<bool>((ref) {
  return switch (ref.watch(mapModeProvider)) {
    TripReadyMode() => switch (ref.watch(modeSelectionProvider)) {
      MapDaySegment() ||
      MapDayRun() ||
      MapMobilitySpan() ||
      MapWaypoint() => true,
      _ => false,
    },
    _ => false,
  };
});
