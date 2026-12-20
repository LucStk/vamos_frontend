import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/objects/route/trip_start/trip_start.dart';

part 'tmp_origin_item_provider.g.dart';

@Riverpod(keepAlive: true)
TripStartItem? tmpOriginItem(Ref ref, MapCameraReader camera) {
  final worldPosition = ref.watch(modeSlotProvider(tripOriginSlot))?.point;

  if (worldPosition == null) return null;
  return TripStartItem<MapTmpOrigin>(
    object: MapTmpOrigin(),
    worldPosition: worldPosition,
  );
}
