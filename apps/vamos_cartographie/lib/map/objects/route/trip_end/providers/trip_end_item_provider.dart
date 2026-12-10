import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_polyline_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/objects/route/trip_end/trip_end_item.dart';

part 'trip_end_item_provider.g.dart';

@Riverpod(keepAlive: true)
TripEndItem? tripEndItem(Ref ref, TripId tripId, MapCameraReader camera) {
  final geometry = ref.watch(
    routeStoreProvider(tripId).select((s) => s.route?.current.geometry),
  );
  if (geometry == null || geometry.isEmpty) return null;

  final wOffset = camera.latLngToWorldOffset(geometry.last);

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
  );
}
