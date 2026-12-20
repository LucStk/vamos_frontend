import 'package:dartz/dartz.dart' hide id;
import 'package:flutter/widgets.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/bounds_mapper.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/geometry_source_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/data/route_failures.dart';
import 'package:path_editor/path_editor.dart';

extension RouteSectionMapper on GMobilitySpan {
  MobilitySpanRemoteModel toMobilityDomain() => MobilitySpanRemoteModel(
    id: MobilitySpanId(id),
    startIndex: startIndex,
    mobilityType: mobilityType.toMobilityDomain(),
  );
}

extension EditSpanMapper on GEditSpan {
  EditSpan toEditSpanDomain() => EditSpan(
    id: MobilitySpanId(id),
    startIndex: startIndex,
    editId: EditId(editId),
    lengthM: lengthM,
    geometrySource: geometrySource.toGeometrySourceDomain(),
  );
}

extension GTripRouteEditingMapper on GTripRouteEditing {
  RouteRemoteModel toRouteModel() => RouteRemoteModel(
    geometry: route.map((m) => m.toLatLng()).toList(),
    startPoint: startPoint.toLatLng(),
    id: TripId(id),
    bounds: bounds?.toMapBounds(),
    source: RouteSource.fromJson(routeSource),
  );
  EditRoutePayload toEditRoutePayload() => EditRoutePayload(
    route: toRouteModel(),
    editSpans: editSpans.map((m) => m.toEditSpanDomain()),
    mobilitySpans: mobilitySpans.map((m) => m.toMobilityDomain()),
  );
}

extension GEditRouteResultMapper on GEditRouteResult {
  Either<RouteEditFailure, EditRoutePayload> toDomain() => switch (this) {
    final GEditRouteResult__asEditRouteSuccess s => Right(
      s.trip.toEditRoutePayload(),
    ),
    final GEditRouteResult__asEditRouteError e => Left(
      routeEditFailureFor(e.code, e.message),
    ),
    _ => Left(UnknownRouteEditFailure(code: G__typename)),
  };
}

extension GRefinementFailureMapper on GRefinementFailure {
  RoutingFailure toRoutingFailure() => RoutingFailure(switch (this) {
    GRefinementFailure.ROUTER_UNAVAILABLE =>
      RoutingFailureReason.routerUnavailable,
    GRefinementFailure.NO_ROUTE_FOUND => RoutingFailureReason.noRouteFound,
    GRefinementFailure.EMPTY_ROUTE => RoutingFailureReason.emptyRoute,
    _ => RoutingFailureReason.unknown,
  });
}

@visibleForTesting
RouteEditFailure routeEditFailureFor(
  GRouteEditErrorCode code,
  String message,
) => switch (code) {
  GRouteEditErrorCode.STALE_ROUTE => StaleRouteFailure(serverMessage: message),
  GRouteEditErrorCode.INVALID_ANCHOR => InvalidRouteAnchorFailure(
    serverMessage: message,
  ),
  GRouteEditErrorCode.INVALID_EDIT => InvalidRouteEditFailure(
    serverMessage: message,
  ),
  GRouteEditErrorCode.TRIP_NOT_FOUND => RouteTripNotFoundFailure(
    serverMessage: message,
  ),
  _ => UnknownRouteEditFailure(code: code.name, serverMessage: message),
};
