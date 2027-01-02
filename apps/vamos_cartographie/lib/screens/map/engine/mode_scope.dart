// injection/app_scope.dart
import 'package:domain_core/domain_core.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/data/data.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_queries.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/poi_near.dart'
    as poi_near;
import 'package:path_editor/path_editor.dart';

part "mode_scope.g.dart";

@Riverpod(keepAlive: true)
HandlerRegistry handlerRegistry(Ref ref) =>
    HandlerRegistry(_AppCommandScope(ref));

final class _AppCommandScope implements AppCommandScope {
  const _AppCommandScope(this._ref);
  final Ref _ref;

  @override
  CameraDirector get director => _ref.read(cameraDirectorProvider);
  @override
  MapCameraController get camera => _ref.read(mapCameraProvider);
  @override
  TripEditor get tripEditor => _ref.read(tripStoreProvider.notifier);
  @override
  UserId? get currentUserId => _ref.read(currentUserIdProvider);

  @override
  PinPlace? poiNear(WorldOffset position, {required double within}) =>
      poi_near.poiNear(
        _ref.read(poiLayerProvider).points,
        _ref.read(mapCameraProvider),
        position,
        within: within,
      );

  @override
  TripScope forTrip(TripId tripId) => _TripScope(_ref, tripId);
}

final class _TripScope implements TripScope {
  const _TripScope(this._ref, this.tripId);
  final Ref _ref;
  final TripId tripId;
  // _AppCommandScope
  @override
  Future<Failure?> ensureTripLoaded() =>
      _ref.read(ensureTripLoadedProvider(tripId).future);

  @override
  Trip get trip => _ref.read(tripRequiredProvider(tripId));

  @override
  RouteEditor get routeEditor => _ref.read(routeStoreProvider(tripId).notifier);

  @override
  WaypointEditor get waypointEditor =>
      _ref.read(waypointStoreProvider(tripId).notifier);

  @override
  PinEditor get pinEditor => _ref.read(pinStoreProvider(tripId).notifier);

  @override
  RouteFields? get route =>
      _ref.read(routeStoreProvider(tripId)).route?.current;

  @override
  void patchRoute(RoutePatchModel value) =>
      _ref.read(routeStoreProvider(tripId).notifier).patchRoute(value);

  @override
  MobilityType? get lastMobility =>
      _ref.read(lastRouteMobilityProvider(tripId));

  @override
  SketchEditor<TripId> get sketchEditor =>
      _ref.read(sketchEditorProvider(tripId).notifier);

  @override
  TripHistory get history => _ref.read(tripHistoryProvider(tripId).notifier);
}
