import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';

part 'pin_queries.g.dart';

@Riverpod(keepAlive: true)
GraphNode<PinFields> pinNode(Ref ref, TripId tripId, PinId id) {
  final node = ref.watch(
    pinStoreProvider(tripId).select((s) => s.pinStore.get(id)),
  );
  if (node == null) {
    throw Exception(
      NotFoundFailure(resourceType: "PinNode", resourceId: "$id"),
    );
  }
  return node;
}

@Riverpod(keepAlive: true)
PinFields pin(Ref ref, TripId tripId, PinId id) {
  return ref.watch(pinNodeProvider(tripId, id).select((s) => s.current));
}

@Riverpod(keepAlive: true)
List<PinId> allPinIds(Ref ref, TripId tripId) {
  return ref.watch(
    pinStoreProvider(tripId).select((s) => s.pinStore.getIds()),
  );
}
