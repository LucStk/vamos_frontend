// injection/app_scope.dart
import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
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

    // Combien de sommets du tracé passent à la route. Le geste est borné vers
    // l'avant, donc on ne devrait jamais voir moins de 1.
    final upTo = (to - frontier.routeEnd).round();
    if (upTo < 1) {
      return Left(UnexpectedFailure(message: 'La frontière n\'a pas avancé.'));
    }

    final plans = await _ref.read(storedSketchesProvider(tripId).future);
    final plan = plans.where((p) => p.id == frontier.planId).firstOrNull;
    final edge = plan?.edges.where((e) => e.id == frontier.edgeId).firstOrNull;
    if (plan == null || edge == null) {
      return Left(
        NotFoundFailure(
          resourceType: 'arête de plan',
          resourceId: frontier.edgeId.value,
        ),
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

    await _cutPlan(plan, edge, upTo);
    return result;
  }

  /// Retire du plan ce que la route vient d'absorber. Le plan qui n'a plus
  /// rien à garder est oublié.
  Future<void> _cutPlan(StoredSketch plan, StoredEdge edge, int upTo) async {
    final store = _ref.read(storedSketchesStoreProvider);
    try {
      final rest = plan.withoutPrefix(edge, upTo);
      await (rest == null
          ? store.remove(tripId, plan.id)
          : store.save(tripId, rest));
    } on Object catch (e, stack) {
      // La route a bien avancé : échouer ici laisse le plan tel quel, donc
      // dessiné par-dessus elle. Mieux que de perdre ce que l'utilisateur
      // avait prévu après la coupe.
      debugPrint('Plan non recoupé : $e\n$stack');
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
