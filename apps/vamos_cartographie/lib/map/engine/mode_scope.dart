// injection/app_scope.dart
import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';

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
  RouteFields? get route =>
      _ref.read(routeStoreProvider(tripId)).route?.current;

  @override
  void patchRoute(RoutePatchModel value) =>
      _ref.read(routeStoreProvider(tripId).notifier).patchRoute(value);

  @override
  MobilityType? get lastMobility =>
      _ref.read(lastRouteMobilityProvider(tripId));

  /// Un tracé par voyage pour l'instant : son id en découle. Le store en garde
  /// déjà plusieurs, ce sera à l'interface de les nommer et de les choisir.
  Id<StoredSketch> get _sketchId => Id<StoredSketch>('sketch-${tripId.value}');

  @override
  Future<void> saveSketch(SketchDraft draft) async {
    final camera = _ref.read(mapCameraProvider);
    try {
      await _ref.read(storedSketchesStoreProvider).save(
        tripId,
        StoredSketch.singleEdge(
          id: _sketchId,
          points: [for (final p in draft.points) camera.worldOffsetToLatLng(p)],
          sources: [
            for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
          ],
          // Les vraies portions du tracé : chacune garde la mobilité dans
          // laquelle elle a été dessinée.
          mobilities: [
            for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
          ],
          start: draft.startAnchor.toRouteAnchor(camera),
          startPoint: camera.worldOffsetToLatLng(draft.startAnchor.point),
          opensAtAnchor: draft.opensAtAnchor,
          end: draft.endAnchor?.toRouteAnchor(camera),
          updatedAt: DateTime.now(),
        ),
      );
    } on Object catch (e, stack) {
      // Garder un tracé est une commodité : l'échouer ne doit pas interrompre
      // l'édition. Sans ce log, l'erreur serait invisible.
      debugPrint('Tracé non gardé : $e\n$stack');
    }
    _ref.invalidate(storedSketchesProvider(tripId));
  }

  @override
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId,
  ) async {
    final route = _ref.read(routeStoreProvider(tripId)).route?.current;
    if (route == null) return null;

    final plans = await _ref.read(storedSketchesProvider(tripId).future);
    for (final plan in plans) {
      if (plan.id != planId) continue;
      for (final edge in plan.edges) {
        if (edge.id != edgeId) continue;
        return plan.draftOf(
          edge,
          tripId: tripId,
          camera: _ref.read(mapCameraProvider),
          route: route,
        );
      }
    }
    return null;
  }

  @override
  Future<void> dropSketch() async {
    await _ref.read(storedSketchesStoreProvider).remove(tripId, _sketchId);
    _ref.invalidate(storedSketchesProvider(tripId));
  }
}
