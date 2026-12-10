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
  Future<Either<Failure, ElevationProfile?>> fetchProposalElevation({
    required TripId tripId,
    required Id proposalId,
  }) => guard(
    () async => (await remote.fetchProposalElevation(
      tripId: tripId,
      proposalId: proposalId,
    ))?.toDomain(),
  );

  @override
  Future<Either<Failure, List<WaySpan>?>> fetchProposalWays({
    required TripId tripId,
    required Id proposalId,
  }) => guard(
    () async => (await remote.fetchProposalWays(
      tripId: tripId,
      proposalId: proposalId,
    ))?.toDomain(),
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
  Future<Either<Failure, EditRoutePayload>> editRoute({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    MobilityType? mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,
    bool autoRoute = true,
  }) async {
    final res = await guardRouteEdit(
      () => remote.editRoute(
        geometry: geometry,
        mobilityType: mobilityType ?? MobilityType.bike,
        tripId: tripId,
        startAnchor: startAnchor,
        endAnchor: endAnchor,
        autoRoute: autoRoute,
      ),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> refineSection({
    required TripId tripId,
    required SpanId sectionId,
  }) async {
    final res = await guardRouteEdit(
      () => remote.refineSection(sectionId: sectionId, tripId: tripId),
    );

    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> setSectionMobility({
    required TripId tripId,
    required SpanId sectionId,
    required MobilityType mobilityType,
  }) async {
    final res = await guardRouteEdit(
      () => remote.setSectionMobility(
        mobilityType: mobilityType,
        sectionId: sectionId,
        tripId: tripId,
      ),
    );

    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> setRangeMobility({
    required TripId tripId,
    required SectionAnchor start,
    required SectionAnchor end,
    required MobilityType mobilityType,
  }) async {
    final res = await guardRouteEdit(
      () => remote.setRangeMobility(
        tripId: tripId,
        start: start,
        end: end,
        mobilityType: mobilityType,
      ),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> recordGpsTrace({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    required MobilityType mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,
  }) async {
    final res = await guardRouteEdit(
      () => remote.recordGpsTrace(
        tripId: tripId,
        geometry: geometry,
        mobilityType: mobilityType,
        startAnchor: startAnchor,
        endAnchor: endAnchor,
      ),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> deleteRoute(TripId tripId) async {
    final res = await guardRouteEdit(() => remote.deleteRoute(tripId: tripId));
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> trimRoute({
    required TripId tripId,
    required EndpointAnchor end,
    required double lengthM,
  }) async {
    final res = await guardRouteEdit(
      () => remote.trimRoute(tripId: tripId, end: end, lengthM: lengthM),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> promoteSketch({
    required TripId tripId,
    required String sketchId,
    required String edgeId,
    required int upTo,
  }) async {
    final res = await guardRouteEdit(
      () => remote.promoteSketch(
        tripId: tripId,
        sketchId: sketchId,
        edgeId: edgeId,
        upTo: upTo,
      ),
    );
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

  @override
  Future<Either<Failure, EditRoutePayload>> demoteRoute({
    required TripId tripId,
    required int cut,
    String? sketchId,
  }) async {
    final res = await guardRouteEdit(
      () => remote.demoteRoute(tripId: tripId, cut: cut, sketchId: sketchId),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, PreviewRoutePayload>> previewRouteEdit({
    required Id<Trip> tripId,
    required List<LatLng> geometry,
    MobilityType? mobilityType,
    RouteAnchor? startAnchor,
    RouteAnchor? endAnchor,
    bool directRoute = false,
  }) async {
    final res = await guardRouteEdit(
      () => remote.previewRouteEdit(
        tripId: tripId,
        geometry: geometry,
        mobilityType: mobilityType,
        startAnchor: startAnchor,
        endAnchor: endAnchor,
        directRoute: directRoute,
      ),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Either<Failure, EditRoutePayload>> commitRouteEdit({
    required Id<Trip> tripId,
    required Id proposalId,
  }) async {
    final res = await guardRouteEdit(
      () => remote.commitRouteEdit(tripId: tripId, proposalId: proposalId),
    );
    return res.flatMap((m) => m.toDomain());
  }

  @override
  Future<Failure?> discardRouteProposal({required Id<Trip> tripId}) async {
    final res = await guardRouteEdit(
      () => remote.discardRouteProposal(tripId: tripId),
    );
    return res.fold((f) => f, (_) => null);
  }
}
