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
  PinEditor get pinEditor;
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
  /// pistes (provenance, mobilité) sont indexées par sommet, et couper entre
  /// deux obligerait à les ré-interpoler.
  Future<Either<Failure, EditRoutePayload>> moveRouteFrontier(double to);

  /// Les plans de ce voyage : le tracé en cours, et ceux qui sont gardés sur
  /// l'appareil. Tout ce qui les regarde est là-bas.
  PlanEditor get planEditor;
  // RouteSpanFields? section(SpanId id);
}
