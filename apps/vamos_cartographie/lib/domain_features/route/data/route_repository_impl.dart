import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:domain_core/domain_core.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/route_edit_exceptions_mappers.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/route_insights_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/route_mappers.dart';
import 'package:vamos_cartographie/domain_features/route/data/route_remote_datasource.dart';

Future<Either<Failure, T>> guardRouteEdit<T>(Future<T> Function() action) =>
    guard(action, graphqlMapper: routeEditFailureFromGraphQLErrors);

class RouteRepositoryImpl extends RouteRepository {
  final RouteRemoteDatasource remote;

  RouteRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, RouteInsights?>> fetchRouteInsights(TripId tripId) =>
      guard(() async => (await remote.fetchRouteInsights(tripId))?.toDomain());

  @override
  Future<Either<Failure, RouteInsights?>> recomputeRouteInsights(
    TripId tripId,
  ) => guard(
    () async => (await remote.recomputeRouteInsights(tripId))?.toDomain(),
  );

  @override
  Future<Either<Failure, EditRoutePayload>> setTripOrigin({
    required TripId tripId,
    required LatLng position,
  }) async {
    final res = await guardRouteEdit(
      () => remote.setTripOrigin(tripId: tripId, position: position),
    );

    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> deleteRoute(TripId tripId) async {
    final res = await guardRouteEdit(() => remote.deleteRoute(tripId: tripId));
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> advanceRoute({
    required TripId tripId,
    required LatLng target,
  }) async {
    final res = await guardRouteEdit(
      () => remote.advanceRoute(tripId: tripId, target: target),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> retreatRoute({
    required TripId tripId,
    required LatLng target,
  }) async {
    final res = await guardRouteEdit(
      () => remote.retreatRoute(tripId: tripId, target: target),
    );
    return res.flatMap((m) => m.toDomain());
  }
}
