import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_map_modes/src/modes/app_mode.dart';

import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/place_origin/place_origin_mode.dart';
import 'package:trip_map_modes/src/modes/shared/slots/search_result_marker_slot.dart';
import 'package:trip_map_modes/src/modes/shared/trip_mode.dart';

class ExploreMode extends AppMode {
  const ExploreMode();

  @override
  Transition onTap(TapGesture g) => switch (g.element) {
    // Un tracé : on entre aussitôt dans le voyage, cadré sur lui : il n'a
    // plus de fiche pour le faire.
    MapTrip e => TripMode.open(e.id, focus: true),
    // La position de l'utilisateur : son menu s'ouvre au-dessus d'elle. Le
    // menu porte l'objet touché ([HitObject]) et non un point ([HitGeo]) :
    // l'interface y propose ce qu'on fait de sa position, qui n'est pas
    // forcément ce qu'on fait d'un point quelconque.
    MapLocalization e => Transition.overlay(
      TapMenu(HitObject(object: e, point: e.position)),
    ),
    // Un point d'intérêt : son menu (nom, catégorie) s'ouvre au-dessus de
    // lui.
    MapPoi e => Transition.overlay(
      TapMenu(HitObject(object: e, point: e.position)),
    ),
    // Le pin d'un lieu cherché : son menu, sur le lieu et non sur le point
    // touché.
    MapSearchResult e => Transition.withState((st) {
      final marker = st.slots.get(searchResultMarkerSlot);
      if (marker == null) return Transition.stay();
      return Transition.overlay(
        TapMenu(HitObject(object: e, point: marker.point)),
      );
    }),
    // Un chemin du réseau mis en avant : son nom s'ouvre au-dessus du point
    // touché. De même pour le tracé de l'itinéraire choisi.
    MapNetworkPath() || MapRouteTrace() => Transition.overlay(g.tapMenu),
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

  /// Crée un voyage parti de [point], nommé [title], puis l'ouvre : le point
  /// est déjà choisi, il n'y a pas à passer par la pose du départ. C'est la
  /// même création qu'au bout de celle-ci ([PlaceNewTripOrigin.validate]).
  static Transition createTripAt(WorldOffset point, {String title = ''}) =>
      const PlaceNewTripOrigin().validate(point, title: title);
}
