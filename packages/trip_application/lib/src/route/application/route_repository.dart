import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/route.dart';
import 'package:trip_application/src/trip/trip.dart';

abstract class RouteRepository {
  /// Élévation et nature des voies de la route ; null si jamais calculées.
  Future<Either<Failure, RouteInsights?>> fetchRouteInsights(TripId tripId);

  /// Relance leur calcul (propriétaire seul) ; null si le trip n'a pas de route.
  Future<Either<Failure, RouteInsights?>> recomputeRouteInsights(TripId tripId);

  Future<Either<Failure, EditRoutePayload>> setTripOrigin({
    required TripId tripId,
    required LatLng position,
  });

  Future<Either<Failure, EditRoutePayload>> deleteRoute(TripId tripId);

  /// La route avance sur ses calques, de son arrivée jusqu'au plus près de
  /// [target]. Les calques ne changent pas : la route les cite.
  Future<Either<Failure, EditRoutePayload>> advanceRoute({
    required TripId tripId,
    required LatLng target,
  });

  /// La route recule jusqu'au plus près de [target], sur ses calques.
  Future<Either<Failure, EditRoutePayload>> retreatRoute({
    required TripId tripId,
    required LatLng target,
  });
}
