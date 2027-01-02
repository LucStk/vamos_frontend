import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_queries.dart';
import 'package:vamos_cartographie/screens/map/objects/pin/pin_item.dart';

part 'pin_item_provider.g.dart';

@Riverpod(keepAlive: true)
PinItem pinItem(
  Ref ref,
  TripId tripId,
  PinId id,
  MapCameraReader cameraReader,
) {
  final d = ref.watch(pinProvider(tripId, id));
  final position = cameraReader.latLngToWorldOffset(d.position);
  return PinItem(
    worldPosition: position,
    object: MapPin(tripId: tripId, id: id),
    kind: d.kind,
    poi: PoiCategory.fromKey(d.poi?.category ?? ''),
  );
}

@Riverpod(keepAlive: true)
List<PointItem> allPinItem(
  Ref ref,
  TripId tripId,
  MapCameraReader camera,
) {
  return [
    for (final id in ref.watch(allPinIdsProvider(tripId)))
      ref.watch(pinItemProvider(tripId, id, camera)),
  ];
}
