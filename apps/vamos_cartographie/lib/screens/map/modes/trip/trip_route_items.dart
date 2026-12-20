import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/screens/map/objects/route/day_segment/providers/day_segment_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';

/// Les journées de la route, une par item : vide tant qu'aucune halte n'en
/// sépare au moins deux.
List<SceneItem> dayRouteItems(Ref ref, TripId tripId, MapCameraReader cam) {
  final days = ref.watch(routeDaysProvider(tripId));
  if (days.length < 2) return const [];
  return [
    for (final d in days)
      ?ref.watch(daySegmentItemProvider(tripId, d.endsAt, cam)),
  ];
}

/// La route en trait, par journées dès qu'une halte en sépare au moins deux,
/// sinon par sections de mobilité (les journées n'existent pas).
List<SceneItem> tripRouteItems(Ref ref, TripId tripId, MapCameraReader cam) {
  final days = dayRouteItems(ref, tripId, cam);
  return days.isEmpty ? ref.watch(allSegmentItemProvider(tripId, cam)) : days;
}
