import 'package:map_engine/src/gesture_engine/gesture_engine.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/app_mode.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';

class ExploreMode extends AppMode {
  const ExploreMode();

  @override
  Transition onTap(TapGesture g) => switch (g.element) {
    // Un tracé : on entre aussitôt dans le voyage, sa fiche ouverte. Pas de
    // cadrage : le tracé est déjà sous le doigt, la lecture cadre le voyage
    // au-dessus de sa fiche.
    MapTrip e => TripMode.open(e.id, showInfo: true),
    // À côté des tracés : rien à faire.
    _ => Transition.stay(),
  };
}
