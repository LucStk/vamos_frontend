import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/gesture_engine/gesture_engine.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:map_engine/src/modes/app_mode.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/modes/place_origin/place_origin_mode.dart';
import 'package:map_engine/src/modes/place_origin/slots/trip_origin_slot.dart';
import 'package:map_engine/src/modes/shared/overlays/context_menu.dart';
import 'package:map_engine/src/modes/shared/trip_mode.dart';

class ExploreMode extends AppMode {
  const ExploreMode();

  @override
  Transition onTap(TapGesture g) => switch (g.element) {
    // Un tracé : on entre aussitôt dans le voyage, sa fiche ouverte. Pas de
    // cadrage : le tracé est déjà sous le doigt, la lecture cadre le voyage
    // au-dessus de sa fiche.
    MapTrip e => TripMode.open(e.id, showInfo: true),
    // La position de l'utilisateur : son menu s'ouvre au-dessus d'elle. Le
    // menu porte l'objet touché ([HitObject]) et non un point ([HitGeo]) :
    // l'interface y propose ce qu'on fait de sa position, qui n'est pas
    // forcément ce qu'on fait d'un point quelconque.
    MapLocalization e => Transition.overlay(
      TapMenu(HitObject(object: e, point: e.position)),
    ),
    // À côté des tracés : rien à faire.
    _ => Transition.stay(),
  };

  /// L'appui tenu ouvre un menu : l'interface le montre pendant qu'on
  /// appuie.
  @override
  bool get actsOnLongPress => true;

  /// Appui long ou clic droit : un menu s'ouvre sur ce point de la carte. La
  /// prochaine pression, où qu'elle soit, le referme ([ContextMenuOverlay]).
  @override
  Transition onLongPress(LongPressGesture g) => _menuAt(g);

  @override
  Transition onSecondaryTap(SecondaryTapGesture g) => _menuAt(g);

  /// Le menu porte sur le point, même pressé sur un tracé : il propose ce
  /// qu'on peut faire de cet endroit.
  Transition _menuAt(PointGesture g) =>
      Transition.overlay(TapMenu(HitGeo(g.world)));

  /// Entre dans la création d'un voyage, son départ déjà posé sur [point] :
  /// il ne reste qu'à le nommer et valider.
  static Transition startTripAt(WorldOffset point) => Transition.to(
    const PlaceNewTripOrigin(),
  ).and(tripOriginSlot, TripOrigin(point));
}
