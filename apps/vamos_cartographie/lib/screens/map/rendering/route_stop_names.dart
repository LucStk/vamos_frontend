import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';

/// Les noms des arrêts de la ligne affichée, sous leurs points
/// (`RouteStopItem`), dès que la vue en contient assez peu pour qu'on les lise.
class RouteStopNames extends ConsumerWidget {
  const RouteStopNames({super.key});

  static const _maxNames = 15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(shownRouteProvider);
    if (route == null) return const SizedBox.shrink();
    final stops = ref.watch(routeStopsProvider(route.id)).value ?? const [];
    final view = MapCamera.of(context).visibleBounds;
    final visible = [
      for (final stop in stops)
        if (stop.name != null && view.contains(stop.position)) stop,
    ];
    if (visible.length > _maxNames) return const SizedBox.shrink();

    return IgnorePointer(
      child: MarkerLayer(
        markers: [
          for (final stop in visible)
            Marker(
              point: stop.position,
              width: 120,
              height: 36,
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  stop.name!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263238),
                    // Lisible sur tous les fonds de carte.
                    shadows: [
                      Shadow(color: Colors.white, blurRadius: 2),
                      Shadow(color: Colors.white, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
