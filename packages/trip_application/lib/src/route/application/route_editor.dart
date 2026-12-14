import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

import 'package:trip_application/trip_application.dart';

mixin RouteEditor on OptimisticRunner<RouteStore> {
  TripId get tripId;
  RouteRepository get routeRepo;

  Future<Either<Failure, EditRoutePayload>> setTripOrigin(
    LatLng position,
  ) async {
    return await run(
      entityKey: tripId,
      onApply: (gs) => gs,
      remote: (_) =>
          routeRepo.setTripOrigin(tripId: tripId, position: position),
      onSuccess: (gs, payload) => RouteStore.fromRemote(route: payload.route),
    );
  }

  Future<Either<Failure, EditRoutePayload>> deleteRoute({
    required TripId tripId,
  }) {
    return run<EditRoutePayload, TripId>(
      entityKey: tripId, // sérialise toutes les éditions de ce trip
      onApply: (_) => null, // pas d'état optimiste : null = ne rien changer
      remote: (_) => routeRepo.deleteRoute(tripId),
      onSuccess: (gs, payload) => gs.replacedByServer(
        remoteRoute: payload.route,
        remoteMobilitySpans: payload.mobilitySpans,
        remoteEditSpans: payload.editSpans,
      ),
      onError: (_, failure) => null, // le logger de run() a déjà tracé l'erreur
    );
  }

  /// Avance la route sur l'itinéraire suivi : voir
  /// [RouteRepository.advanceRoute]. Les pins accrochés à ce qu'elle gagne
  /// deviennent des étapes : à l'appelant de relire ce qui en dépend.
  Future<Either<Failure, EditRoutePayload>> advanceRoute(LatLng target) =>
      _moveEnd(() => routeRepo.advanceRoute(tripId: tripId, target: target));

  /// Fait reculer la route : voir [RouteRepository.retreatRoute].
  Future<Either<Failure, EditRoutePayload>> retreatRoute(LatLng target) =>
      _moveEnd(() => routeRepo.retreatRoute(tripId: tripId, target: target));

  Future<Either<Failure, EditRoutePayload>> _moveEnd(
    Future<Either<Failure, EditRoutePayload>> Function() remote,
  ) {
    return run<EditRoutePayload, TripId>(
      entityKey: tripId,
      onApply: (_) => null,
      remote: (_) => remote(),
      onSuccess: (gs, payload) => gs.replacedByServer(
        remoteRoute: payload.route,
        remoteMobilitySpans: payload.mobilitySpans,
        remoteEditSpans: payload.editSpans,
      ),
      onError: (_, failure) => null,
    );
  }

  /// Des calques ont changé en mémoire : la route qui passe par eux les suit
  /// tout de suite, recalculée ici comme le fera le serveur
  /// ([RouteSource.resolved], [RouteSource.derive]). [confirmed] attend
  /// l'écriture au serveur et relit la route qu'il a recalculée ; s'il
  /// échoue, la route revient à ce qu'elle était.
  ///
  /// Pas sérialisé avec les autres éditions : la route doit bouger au geste,
  /// pas après celles qui attendent le serveur.
  Future<Either<Failure, Unit>> followLayers(
    List<StoredSketch> plans, {
    required Future<Either<Failure, Unit>> Function() confirmed,
  }) {
    RouteStore? before;
    return run<Unit, TripId>(
      onApply: (gs) {
        final source = gs.route?.current.source;
        if (source == null) return null;
        before = gs;
        final resolved = source.resolved(plans);
        return gs.derivedFromLayers(resolved?.derive(plans), resolved);
      },
      remote: (_) => confirmed(),
      onError: (_, failure) => before,
    );
  }
}
