import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/ui/shared/menus/map_point_menu.dart';

/// Le menu du curseur, dans son voyage : posé au-dessus du curseur (appui
/// long, clic droit, résultat de recherche), à la place du panneau du bas.
///
/// - Sur la route : tracer ou dessiner depuis ce point.
/// - Ailleurs : tracer jusqu'ici ; sans route, calculer ou tirer une ligne
///   droite depuis le départ.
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
    final mobility = ref.watch(sketchMobilityTypeProvider);
    void apply(Transition t) => ref.applyTransition(t);

    void trace(
      Transition Function(
        TripId tripId,
        HitObject<RouteElements> from,
        WorldOffset cursor,
        MobilityType mobility,
      )
      action,
    ) {
      final from = traceStart(ref, tripId);
      if (from == null) return;
      apply(action(tripId, from, cursor.point, mobility));
    }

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
      else if (hasRoute)
        MapMenuAction(
          icon: Icons.draw,
          label: 'Tracer jusqu’ici',
          onTap: () => trace(SketchEdition.routeToCursor),
        )
      else ...[
        // Sans route, le tracé part du départ.
        MapMenuAction(
          icon: Icons.alt_route,
          label: 'Calculer jusqu’ici',
          onTap: () => trace(SketchEdition.routeToCursor),
        ),
        MapMenuAction(
          icon: Icons.timeline,
          label: 'Ligne droite jusqu’ici',
          onTap: () => trace(SketchEdition.straightToCursor),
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
