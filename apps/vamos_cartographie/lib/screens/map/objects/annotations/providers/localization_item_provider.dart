import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/services/user_location/user_location_provider.dart';
import 'package:vamos_cartographie/core/services/user_location/user_location_domain.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/localization_item.dart';

part 'localization_item_provider.g.dart';

@Riverpod(keepAlive: true)
LocalizationItem? localizationItem(Ref ref, MapCameraReader camera) {
  final location = ref.watch(userLocationProvider);

  if (location case final UserPositionActive activeLocation) {
    final world = camera.latLngToWorldOffset(activeLocation.position);
    return LocalizationItem(
      object: MapLocalization(
        accuracy: activeLocation.accuracy,
        heading: activeLocation.heading,
        position: world,
      ),
      worldPosition: world,
    );
  }
  return null;
}
