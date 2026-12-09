// injection/app_scope.dart
import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';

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
  PlanEditor get planEditor =>
      _ref.read(planStoreProvider(tripId).notifier);


  @override
  Future<Either<Failure, EditRoutePayload>> moveRouteFrontier(double to) async {
    final camera = _ref.read(mapCameraProvider);
    final frontier = _ref.read(routeFrontierProvider(tripId, camera));
    final route = _ref.read(routeStoreProvider(tripId)).route?.current;

    // La frontière a disparu entre le geste et son écriture : le tracé a été
    // effacé ailleurs, ou la route rechargée.
    if (frontier == null || route == null) {
      return Left(
        NotFoundFailure(
          resourceType: 'frontière de route',
          resourceId: tripId.value,
        ),
      );
    }

    // De combien de sommets la frontière a bougé : en avant, la route absorbe
    // le début du tracé ; en arrière, elle lui rend ce qu'elle abandonne.
    final moved = (to - frontier.routeEnd).round();
    if (moved > 0) return _absorb(frontier, moved);
    if (moved < 0) {
      return _giveBack(frontier, route, frontier.routeEnd.round() + moved);
    }
    return Left(UnexpectedFailure(message: 'La frontière n\'a pas bougé.'));
  }

  /// La route avance de [upTo] sommets sur le tracé : ce qu'elle dépasse
  /// devient de la route, et le plan ne garde que le reste.
  ///
  /// Une seule écriture au serveur : la route et le plan changent ensemble,
  /// modalités et provenance comprises.
  Future<Either<Failure, EditRoutePayload>> _absorb(
    RouteFrontier frontier,
    int upTo,
  ) async {
    final at = frontier.sketch;
    if (at == null) {
      return Left(
        NotFoundFailure(resourceType: 'arête de plan', resourceId: tripId.value),
      );
    }
    final result = await routeEditor.promoteSketch(
      sketchId: at.planId.value,
      edgeId: at.edgeId.value,
      upTo: upTo,
    );
    if (result.isRight()) planEditor.routeMovedPlans();
    return result;
  }

  /// La route recule jusqu'au sommet [cut] : ce qu'elle abandonne redevient du
  /// tracé, ses portions avec lui — dans le plan qui la prolonge, ou dans un
  /// neuf.
  ///
  /// Reculer ne détruit donc rien — c'est ce qui distingue ce geste de la
  /// suppression d'une portion.
  Future<Either<Failure, EditRoutePayload>> _giveBack(
    RouteFrontier frontier,
    RouteFields route,
    int cut,
  ) async {
    if (cut < 1 || cut >= route.geometry.length - 1) {
      return Left(UnexpectedFailure(message: 'Coupe hors de la route.'));
    }
    final result = await routeEditor.demoteRoute(
      cut: cut,
      sketchId: frontier.sketch?.planId.value,
    );
    if (result.isRight()) planEditor.routeMovedPlans();
    return result;
  }
}