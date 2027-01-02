import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/shown_route_provider.dart';

/// Montre le tracé de [route] sur la carte, cadrée sur lui.
void showRoute(WidgetRef ref, PlaceResult route) {
  ref.read(shownRouteProvider.notifier).show(route);
  if (route.bbox case final bounds?) {
    ref.read(cameraDirectorProvider).submit(CameraRequest(FitBounds(bounds)));
  }
}
