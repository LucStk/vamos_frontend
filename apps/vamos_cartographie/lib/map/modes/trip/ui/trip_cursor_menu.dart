import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/route_cursor.dart';
import 'package:vamos_cartographie/map/ui/shared/menus/map_point_menu.dart';

/// Le menu du curseur, dans son voyage : posé au-dessus du curseur (appui
/// long, clic droit, résultat de recherche), à la place du panneau du bas.
///
/// - Sur la route : tracer ou dessiner depuis ce point.
/// - Ailleurs : calculer un itinéraire ou tirer une ligne droite jusqu'ici,
///   depuis l'arrivée de la route (ou son départ, tant qu'elle n'a aucun
///   point). C'est un calque neuf, et la route avance dessus.
/// - Créer une étape (s'il y a une route), un pin, déplacer le départ (tant
///   qu'il n'y a pas de route : le serveur refuse ensuite).
/// - « Trouver une route » : annoncé, pas encore branché.
///
/// La mobilité des tracés est celle du crayon. Toucher la carte dans le vide,
/// ou le retour, retire le curseur et son menu.
class TripCursorMenu extends ConsumerWidget {
  const TripCursorMenu({
    super.key,
    required this.tripId,
    required this.cursor,
    required this.hasRoute,
  });

  final TripId tripId;
  final SearchResultMarker cursor;

  /// Le voyage a une route, et non seulement son départ.
  final bool hasRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void apply(Transition t) => ref.applyTransition(t);

    // Le curseur repose sur la route : le tracé peut partir d'ici.
    final anchor = hasRoute ? cursor.anchor : null;

    final tracing = [
      if (anchor != null)
        MapMenuAction(
          icon: Icons.edit_outlined,
          label: cursor.onExtremity
              ? 'Dessiner depuis ici'
              : 'Tracer depuis ici',
          onTap: () => apply(drawFrom(ref, tripId, anchor, originOnly: false)),
        )
      else ...[
        MapMenuAction(
          icon: Icons.alt_route,
          label: 'Calculer jusqu’ici',
          onTap: () =>
              lineToCursor(ref, context, tripId, cursor.point, computed: true),
        ),
        MapMenuAction(
          icon: Icons.timeline,
          label: 'Ligne droite jusqu’ici',
          onTap: () =>
              lineToCursor(ref, context, tripId, cursor.point, computed: false),
        ),
      ],
    ];

    return MapPointMenu(
      at: cursor.point,
      title: switch (anchor?.object) {
        MapTripStart() => 'Départ de la route',
        MapTripEnd() => 'Arrivée de la route',
        null => null,
        _ => 'Sur la route',
      },
      actions: [
        ...tracing,
        if (hasRoute)
          MapMenuAction(
            icon: Icons.add_location_alt_outlined,
            label: 'Créer une étape ici',
            onTap: () =>
                apply(CursorActions.createWaypoint(tripId, cursor.point)),
          ),
        MapMenuAction(
          icon: Icons.push_pin_outlined,
          label: 'Créer un pin ici',
          onTap: () => apply(CursorActions.createPin(tripId, cursor.point)),
        ),
        if (!hasRoute)
          MapMenuAction(
            icon: Icons.flag_outlined,
            label: 'Déplacer le départ ici',
            onTap: () => apply(CursorActions.moveOrigin(tripId, cursor.point)),
          ),
        // Pas encore branché : annoncé, grisé.
        const MapMenuAction(
          icon: Icons.travel_explore,
          label: 'Trouver une route',
          onTap: null,
        ),
      ],
    );
  }
}
