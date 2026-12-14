import 'package:latlong2/latlong.dart';

import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';

/// Datasource distant pour les opérations sur les trips.
/// Communique directement avec le backend via le ferryClient Ferry (GraphQL).
/// Retourne des types GQL bruts – c'est le repository qui se charge
/// de les convertir en modèles domaine via [TripMapper].
class RouteRemoteDatasource {
  final Client ferryClient;

  RouteRemoteDatasource(this.ferryClient);

  /// Null : jamais calculées.
  Future<GRouteInsightsFields?> fetchRouteInsights(TripId tripId) async {
    final data = await ferryClient.execute(
      GFetchRouteInsightsReq(
        vars: GFetchRouteInsightsVars(tripId: tripId.value),
      ),
    );
    return data.routeInsights;
  }

  /// Null : le trip n'a pas de route.
  Future<GRouteInsightsFields?> recomputeRouteInsights(TripId tripId) async {
    final data = await ferryClient.execute(
      GRecomputeRouteInsightsReq(
        vars: GRecomputeRouteInsightsVars(tripId: tripId.value),
      ),
    );
    return data.recomputeRouteInsights;
  }

  Future<GEditRouteResult> setTripOrigin({
    required Id<Trip> tripId,
    required LatLng position,
  }) async {
    final data = await ferryClient.execute(
      GSetTripOriginReq(
        vars: GSetTripOriginVars(
          tripId: tripId.value,
          origin: position.toGQLInput(),
        ),
      ),
    );
    return data.setTripOrigin;
  }

  Future<GEditRouteResult> deleteRoute({required Id<Trip> tripId}) async {
    final data = await ferryClient.execute(
      GDeleteRouteReq(vars: GDeleteRouteVars(tripId: tripId.value)),
    );
    return data.deleteRoute;
  }

  Future<GEditRouteResult> advanceRoute({
    required Id<Trip> tripId,
    required LatLng target,
  }) async {
    final data = await ferryClient.execute(
      GAdvanceRouteReq(
        vars: GAdvanceRouteVars(
          tripId: tripId.value,
          input: _moveInput(target),
        ),
      ),
    );
    return data.advanceRoute;
  }

  Future<GEditRouteResult> retreatRoute({
    required Id<Trip> tripId,
    required LatLng target,
  }) async {
    final data = await ferryClient.execute(
      GRetreatRouteReq(
        vars: GRetreatRouteVars(
          tripId: tripId.value,
          input: _moveInput(target),
        ),
      ),
    );
    return data.retreatRoute;
  }

  static GMoveRouteInput _moveInput(LatLng target) => GMoveRouteInput(
    lat: target.latitude,
    lng: target.longitude,
    updatedAt: Value.present(DateTime.now().toUtc().toIso8601String()),
  );
}
