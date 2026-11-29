import 'package:map_engine/src/gesture_engine/gesture_engine.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/app_mode.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/modes/shared/slots/selection_slot.dart';

class ExploreMode extends AppMode {
  const ExploreMode();

  @override
  Set<Slot> get retainedSlots => const {selectionSlot};

  @override
  Transition onTap(TapGesture g) => switch (g.element) {
    // Un tracé : son voyage passe en avant, et le panneau des cartes s'ouvre
    // sur sa carte résumé. On n'entre plus dans le voyage depuis la carte :
    // c'est la description, ouverte depuis la carte résumé, qui y mène.
    MapTrip e => selectTrip(e),
    // À côté des tracés : plus rien en avant, les cartes se retirent.
    _ => Transition.set<MapObject>(selectionSlot, null),
  };

  static Transition selectTrip(MapTrip trip) =>
      Transition.set(selectionSlot, trip);
}
