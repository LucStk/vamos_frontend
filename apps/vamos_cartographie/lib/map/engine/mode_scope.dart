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

  /// Un id qu'aucun plan gardé n'occupe.
  ///
  /// Le premier tracé d'un voyage prend le nom simple ; les suivants se
  /// distinguent par l'instant de leur création, sans compteur à tenir.
  Future<Id<StoredSketch>> _freePlanId() async {
    final base = 'sketch-${tripId.value}';
    final taken = {
      for (final p in await _ref.read(storedSketchesProvider(tripId).future))
        p.id.value,
    };
    return Id<StoredSketch>(
      taken.contains(base)
          ? '$base-${DateTime.now().microsecondsSinceEpoch}'
          : base,
    );
  }

  @override
  Future<void> saveSketch(SketchDraft draft) async {
    final anchor = draft.startAnchor;
    if (anchor is! RouteSketchAnchor) {
      // Une branche s'écrit autrement : elle coupe l'arête dont elle part
      // (`StoredSketch.forkedAt`) au lieu de faire un plan à elle. Le geste
      // qui en produirait une n'existe pas encore, et l'écrire comme un tracé
      // ordinaire remplacerait le plan hôte.
      debugPrint('Branche non gardée : son écriture reste à faire.');
      return;
    }

    final camera = _ref.read(mapCameraProvider);
    try {
      // Le tracé reste dans le plan où il a commencé : sans cette mémoire, le
      // deuxième tracé d'un voyage remplacerait le premier.
      final id =
          _ref.read(draftPlanIdProvider(tripId)) ?? await _freePlanId();
      await _ref.read(storedSketchesStoreProvider).save(
        tripId,
        StoredSketch.singleEdge(
          id: id,
          points: [for (final p in draft.points) camera.worldOffsetToLatLng(p)],
          sources: [
            for (final s in draft.sources) StoredSpan(s.startIndex, s.value),
          ],
          // Les vraies portions du tracé : chacune garde la mobilité dans
          // laquelle elle a été dessinée.
          mobilities: [
            for (final s in draft.mobilities) StoredSpan(s.startIndex, s.value),
          ],
          start: anchor.toRouteAnchor(camera),
          startPoint: camera.worldOffsetToLatLng(anchor.point),
          opensAtAnchor: draft.opensAtAnchor,
          end: draft.endAnchor?.toRouteAnchor(camera),
          updatedAt: DateTime.now(),
        ),
      );
      _ref.read(draftPlanIdProvider(tripId).notifier).keep(id);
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

    await _cutPlan(plan, edge, upTo);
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

    final store = _ref.read(storedSketchesStoreProvider);
    try {
      final (plan, edge) = await _planEdge(frontier.sketch);
      await store.save(
        tripId,
        plan == null || edge == null
            // Rien ne prolongeait la route : la portion rendue fait le plan.
            ? StoredSketch.fromRoutePortion(
                id: await _freePlanId(),
                points: returned,
                sources: sources,
                mobilities: mobilities,
                updatedAt: DateTime.now(),
              )
            : plan.withPrefix(
                edge,
                points: returned,
                sources: sources,
                mobilities: mobilities,
              ),
      );
    } on Object catch (e, stack) {
      // La route a bien reculé : échouer ici perd la portion rendue, alors
      // qu'elle n'est plus de la route. C'est le seul endroit où la frontière
      // peut faire disparaître quelque chose.
      debugPrint('Portion rendue non gardée : $e\n$stack');
    }
    _ref.invalidate(storedSketchesProvider(tripId));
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
  Future<void> dropPlan(Id<StoredSketch> planId) async {
    await _ref.read(storedSketchesStoreProvider).remove(tripId, planId);
    // C'était celui qu'on éditait : son prochain enregistrement ne doit pas le
    // faire revenir sous le même nom.
    if (_ref.read(draftPlanIdProvider(tripId)) == planId) {
      _ref.read(draftPlanIdProvider(tripId).notifier).forget();
    }
    _ref.invalidate(storedSketchesProvider(tripId));
  }

  @override
  Future<void> renamePlan(Id<StoredSketch> planId, String? title) async {
    final store = _ref.read(storedSketchesStoreProvider);
    try {
      final plans = await _ref.read(storedSketchesProvider(tripId).future);
      final plan = plans.where((p) => p.id == planId).firstOrNull;
      if (plan == null) return;
      await store.save(
        tripId,
        plan.renamed(title == null || title.isEmpty ? null : title),
      );
    } on Object catch (e, stack) {
      debugPrint('Plan non renommé : $e\n$stack');
    }
    _ref.invalidate(storedSketchesProvider(tripId));
  }

  @override
  void startNewSketch() =>
      _ref.read(draftPlanIdProvider(tripId).notifier).forget();

  @override
  Future<void> setPlanMobility({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
    required MobilityType mobilityType,
  }) async {
    final store = _ref.read(storedSketchesStoreProvider);
    try {
      final (plan, edge) = await _planEdge((planId: planId, edgeId: edgeId));
      if (plan == null || edge == null) return;

      // Du continu aux sommets : la portion visée s'élargit jusqu'à ceux qui
      // l'encadrent, plutôt que de laisser un bout de segment sans mobilité.
      final a = from.floor().clamp(0, edge.pointCount - 1);
      final b = to.ceil().clamp(0, edge.pointCount - 1);
      if (a >= b) return;

      await store.save(
        tripId,
        plan.withMobility(edge, from: a, to: b, mobility: mobilityType),
      );
    } on Object catch (e, stack) {
      debugPrint('Mobilité du tracé non posée : $e\n$stack');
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
        final draft = plan.draftOf(
          edge,
          tripId: tripId,
          camera: _ref.read(mapCameraProvider),
          route: route,
        );
        // Reprendre un plan, c'est continuer celui-là : ses prochains
        // enregistrements doivent le retrouver, pas en créer un autre.
        if (draft != null) {
          _ref.read(draftPlanIdProvider(tripId).notifier).keep(planId);
        }
        return draft;
      }
    }
    return null;
  }

  @override
  Future<void> dropSketch() async {
    final id = _ref.read(draftPlanIdProvider(tripId));
    // Rien n'a encore été gardé : il n'y a pas de plan à oublier, et surtout
    // pas celui d'un autre tracé.
    if (id == null) return;
    await _ref.read(storedSketchesStoreProvider).remove(tripId, id);
    _ref.read(draftPlanIdProvider(tripId).notifier).forget();
    _ref.invalidate(storedSketchesProvider(tripId));
  }
}
