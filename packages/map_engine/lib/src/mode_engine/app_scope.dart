// command/scopes.dart
import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

import "package:user_profile_application/user_profile_application.dart";

// command/scopes.dart
abstract class AppCommandScope {
  CameraDirector get director;
  MapCameraController get camera;
  TripEditor get tripEditor; // global : crée/liste les trips
  UserId? get currentUserId;
  TripScope forTrip(TripId tripId);
}

/// Tout ce qui dépend d'un trip précis.
abstract class TripScope {
  // AppCommandScope
  Future<Failure?> ensureTripLoaded();

  Trip get trip;
  RouteEditor get routeEditor;
  WaypointEditor get waypointEditor;
  RouteFields? get route;
  void patchRoute(RoutePatchModel value);

  /// Modalité du dernier tracé de la route, `null` si elle n'a pas encore de
  /// span de modalité.
  ///
  /// L'engine la lit à l'ouverture du voyage ([ResolveTripEntry]) : c'est la
  /// modalité dont part un nouveau tracé, et celle que montre l'arrivée d'un
  /// voyage en cours. Les spans eux-mêmes restent hors de sa vue.
  MobilityType? get lastMobility;

  /// Avance la frontière route / tracé jusqu'à [to], position sur la
  /// polyligne continue des deux (voir `FrontierDragDetail`) : la route
  /// absorbe le début du tracé gardé, qui ne garde que le reste.
  ///
  /// Le point exact est arrondi au sommet le plus proche du tracé : ses
  /// calques (provenance, mobilité) sont indexés par sommet, et couper entre
  /// deux obligerait à les ré-interpoler.
  Future<Either<Failure, EditRoutePayload>> moveRouteFrontier(double to);

  /// Oublie le plan [planId] : celui qu'on a désigné sur la carte, qui n'est
  /// pas forcément celui du tracé en cours.
  Future<void> dropPlan(Id<StoredSketch> planId);

  /// Renomme le plan [planId]. Un titre vide lui retire son nom.
  Future<void> renamePlan(Id<StoredSketch> planId, String? title);

  /// Donne [mobilityType] à la portion de l'arête [edgeId] comprise entre les
  /// positions continues [from] et [to] de sa polyligne.
  ///
  /// L'application les ramène aux sommets, qui sont le repère des calques : la
  /// portion visée s'élargit donc jusqu'aux sommets qui l'encadrent.
  Future<void> setPlanMobility({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double from,
    required double to,
    required MobilityType mobilityType,
  });

  /// L'engine du tracé de ce voyage.
  SketchScope get sketch;

  /// Le sommet de l'arête [edgeId] le plus proche de [position] sur sa
  /// polyligne, prêt à ancrer une branche. Null si l'arête n'est plus là.
  ///
  /// Un sommet, et non le point exact du doigt : les deux calques d'une arête
  /// sont indexés par sommet, et fourcher entre deux obligerait à les
  /// ré-interpoler. C'est la même règle que la frontière route / tracé.
  PlanSketchAnchor? planAnchorAt({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  });

  /// Rend le tracé d'une arête gardée, prêt à être adopté.
  ///
  /// Null si cette arête ne peut pas être éditée telle quelle : c'est le cas
  /// d'une arête qui part d'une fourche, tant que l'ancre d'un tracé doit être
  /// un élément de la route.
  Future<SketchDraft?> loadSketch(
    Id<StoredSketch> planId,
    Id<StoredEdge> edgeId,
  );
  // RouteSpanFields? section(SpanId id);
}
