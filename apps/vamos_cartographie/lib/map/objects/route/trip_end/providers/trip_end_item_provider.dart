import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_polyline_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/objects/route/trip_end/trip_end_item.dart';

part 'trip_end_item_provider.g.dart';

@Riverpod(keepAlive: true)
TripEndItem? tripEndItem(Ref ref, TripId tripId, MapCameraReader camera) {
  final geometry = ref.watch(
    routeStoreProvider(tripId).select((s) => s.route?.current.geometry),
  );
  if (geometry == null || geometry.isEmpty) return null;

  // Pendant le geste, le marqueur suit le doigt sur la polyligne continue :
  // c'est lui qui montre où la coupe tombera. Au repos, il est au bout de la
  // route.
  final frontier = ref.watch(routeFrontierProvider(tripId, camera));
  final drag = ref.watch(modeSlotProvider(routeFrontierSlot));
  final wOffset = frontier != null && drag != null
      ? frontier.line.pointAt(drag.at)
      : camera.latLngToWorldOffset(geometry.last);

  // Voyage en cours : le bout de la route porte la modalité du dernier tracé,
  // celle dont part un nouveau tracé. Terminé, c'est le drapeau d'arrivée.
  // Un statut absent est un voyage dont l'auteur n'a encore rien dit : pas
  // terminé.
  final finished = ref.watch(
    tripProvider(tripId).select((t) => t?.status == TripStatus.finished),
  );

  return TripEndItem(
    object: MapTripEnd(tripId),
    worldPosition: wOffset,
    polyline: ref.watch(routePolylineProvider(tripId, camera)),
    ongoingMobility: finished
        ? null
        : ref.watch(lastRouteMobilityProvider(tripId)),
    frontier: frontier,
  );
}
