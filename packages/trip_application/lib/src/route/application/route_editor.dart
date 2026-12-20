import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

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

  /// La route telle qu'elle était quand on a saisi son curseur : ce que
  /// [showCursorAt] montre en part, et ce qu'on retrouve en le lâchant.
  RouteStore? _held;

  /// Le curseur, tenu, est posé en [target] (sur un calque de [sketches]) : la
  /// route le suit tout de suite, recalculée ici ([moveRouteCursor]). Rien
  /// ne part au serveur avant [moveCursor].
  void showCursorAt(LatLng target, List<StoredSketch> sketches) {
    final base = _held ??= state;
    state = _movedTo(base, target, sketches)?.store ?? base;
  }

  /// Le curseur est relâché sans être posé : la route revient où elle était.
  void releaseCursor() {
    final base = _held;
    _held = null;
    if (base != null) state = base;
  }

  /// Pose le curseur en [target] : la route avance ou recule jusque-là, tout
  /// de suite ici, puis au serveur, qui a le dernier mot. Si le client ne
  /// sait pas la déplacer (une ancienne route, sans calques en référence),
  /// [forwardIfUnknown] dit au serveur dans quel sens aller.
  Future<Either<Failure, EditRoutePayload>> moveCursor(
    LatLng target,
    List<StoredSketch> sketches, {
    required bool forwardIfUnknown,
  }) {
    final base = _held ?? state;
    _held = null;
    final moved = _movedTo(base, target, sketches);
    final forward = moved?.forward ?? forwardIfUnknown;
    return run<EditRoutePayload, TripId>(
      // La route bouge au geste ; l'écriture, elle, attend son tour.
      onApply: (_) => moved?.store ?? base,
      remote: (_) => mutationQueue.enqueue(
        tripId,
        () => forward
            ? routeRepo.advanceRoute(tripId: tripId, target: target)
            : routeRepo.retreatRoute(tripId: tripId, target: target),
      ),
      onSuccess: (gs, payload) => gs.replacedByServer(
        remoteRoute: payload.route,
        remoteMobilitySpans: payload.mobilitySpans,
        remoteEditSpans: payload.editSpans,
      ),
      onError: (_, failure) => base,
    );
  }

  /// [base] avec son curseur posé en [target], si le client sait l'y mettre.
  ({RouteStore store, bool forward})? _movedTo(
    RouteStore base,
    LatLng target,
    List<StoredSketch> sketches,
  ) {
    final route = base.route?.current;
    if (route == null) return null;
    // Une route sans calques en référence, mais qui a déjà une géométrie :
    // seul le serveur sait la déplacer.
    if (route.source == null && route.geometry.isNotEmpty) return null;
    final move = moveRouteCursor(
      route.source,
      target,
      sketches,
      origin: route.startPoint,
    );
    if (move == null) return null;
    final derived = move.source.derive(sketches);
    if (derived == null) return null;
    return (
      store: base.derivedFromLayers(derived, move.source),
      forward: move.forward,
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
    List<StoredSketch> sketches, {
    required Future<Either<Failure, Unit>> Function() confirmed,
  }) {
    RouteStore? before;
    return run<Unit, TripId>(
      onApply: (gs) {
        final source = gs.route?.current.source;
        if (source == null) return null;
        before = gs;
        final resolved = source.resolved(sketches);
        return gs.derivedFromLayers(resolved?.derive(sketches), resolved);
      },
      remote: (_) => confirmed(),
      onError: (_, failure) => before,
    );
  }
}
