// injection/app_scope.dart
import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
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
    if (moved > 0) return _absorb(frontier, route, moved);
    if (moved < 0) {
      return _giveBack(frontier, route, frontier.routeEnd.round() + moved);
    }
    return Left(UnexpectedFailure(message: 'La frontière n\'a pas bougé.'));
  }

  /// La route avance de [upTo] sommets sur le tracé : ce qu'elle dépasse
  /// devient de la route, et le plan ne garde que le reste.
  Future<Either<Failure, EditRoutePayload>> _absorb(
    RouteFrontier frontier,
    RouteFields route,
    int upTo,
  ) async {
    final (plan, edge) = await _planEdge(frontier.sketch);
    if (plan == null || edge == null) {
      return Left(
        NotFoundFailure(resourceType: 'arête de plan', resourceId: tripId.value),
      );
    }

    final line = plan.lineOf(edge, onRoute: (a) => routePointOf(a, route));

    // La route ne s'ancre au bout du tracé que si la coupe l'atteint. Refermée
    // sur une de ses sections, elle a pu raccourcir : les positions des points
    // envoyés ne sont alors plus prévisibles, donc les portions suivantes ne
    // sont pas reposables.
    final endAnchor = upTo == edge.pointCount - 1
        ? plan.node(edge.to).anchor
        : null;

    final result = await routeEditor.editRoute(
      // L'ancre de départ ne compte pas parmi les points : le serveur sait
      // déjà où la route s'arrête.
      geometry: line.sublist(1, upTo + 1),
      // `EditRouteInput` ne prend qu'une modalité : celle de la première
      // portion. Les suivantes sont reposées après, une par une.
      mobilityType: edge.mobilities.first.value,
      startAnchor: const EndRouteAnchor(),
      endAnchor: endAnchor,
      // Comme la validation depuis l'outil : le tracé est gardé tel quel, donc
      // la route gagne exactement les points envoyés.
      autoRoute: false,
    );

    if (result.isLeft()) return result;

    // La géométrie est écrite dans une seule modalité : les portions suivantes
    // se reposent une par une. La route a gagné exactement les points envoyés,
    // donc le sommet i du tracé est à la position `routeEnd + i`.
    if (endAnchor == null) {
      final failure = await applyExtraMobilities(
        routeEditor,
        runs: [for (final s in edge.mobilities) (s.startIndex, s.value)],
        written: edge.mobilities.first.value,
        lastIndex: upTo,
        positionOf: (i) => frontier.routeEnd + i,
      );
      if (failure != null) {
        // La route a bien avancé : seules ses couleurs sont incomplètes.
        debugPrint('Modalités de la portion absorbée : $failure');
      }
    }

    await planEditor.cutPlan((planId: plan.id, edgeId: edge.id), upTo);
    return result;
  }

  /// La route recule jusqu'au sommet [cut] : ce qu'elle abandonne redevient du
  /// tracé, ses portions avec lui.
  ///
  /// Reculer ne détruit donc rien — c'est ce qui distingue ce geste de la
  /// suppression d'une portion.
  Future<Either<Failure, EditRoutePayload>> _giveBack(
    RouteFrontier frontier,
    RouteFields route,
    int cut,
  ) async {
    final geometry = route.geometry;
    if (cut < 1 || cut >= geometry.length - 1) {
      return Left(UnexpectedFailure(message: 'Coupe hors de la route.'));
    }

    // Lu avant de raccourcir : après, la route ne sait plus ce qu'elle avait.
    // La coupe devient le sommet 0 de la portion rendue.
    final returned = geometry.sublist(cut);
    final mobilities = _atLeastOne(
      spansAfterCut([
        for (final s in _ref.read(mobilitySpansProvider(tripId)))
          StoredSpan(s.startIndex, s.mobilityType),
      ], cut),
      MobilityType.walk,
    );
    final sources = _atLeastOne(
      spansAfterCut([
        for (final s in _ref.read(editSpansProvider(tripId)))
          StoredSpan(s.startIndex, s.geometrySource),
      ], cut),
      GeometrySource.computed,
    );

    final result = await routeEditor.trimRoute(
      end: const EndRouteAnchor(),
      lengthM: lengthBetweenPositionsM(
        geometry,
        geometry.length - 1.0,
        cut.toDouble(),
      ),
    );
    if (result.isLeft()) return result;

    await planEditor.keepReturned(
      at: frontier.sketch,
      points: returned,
      sources: sources,
      mobilities: mobilities,
    );
    return result;
  }

  /// Le plan et l'arête que la frontière désigne, s'ils sont toujours là.
  Future<(StoredSketch?, StoredEdge?)> _planEdge(FrontierEdge? at) async {
    if (at == null) return (null, null);
    final plans = await _ref.read(storedSketchesProvider(tripId).future);
    final plan = plans.where((p) => p.id == at.planId).firstOrNull;
    final edge = plan?.edges.where((e) => e.id == at.edgeId).firstOrNull;
    return (plan, edge);
  }

  /// Un calque de route n'a pas toujours de portion (route lue, jamais
  /// éditée) : une arête en veut au moins une, sinon elle est illisible.
  List<StoredSpan<T>> _atLeastOne<T extends Object>(
    List<StoredSpan<T>> spans,
    T fallback,
  ) => spans.isEmpty ? [StoredSpan(0, fallback)] : spans;
}