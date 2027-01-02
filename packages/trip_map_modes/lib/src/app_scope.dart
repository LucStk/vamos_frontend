// command/scopes.dart
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

import "package:user_profile_application/user_profile_application.dart";
import 'package:path_editor/path_editor.dart';

/// Ce que l'application prête aux commandes des modes du voyage.
abstract class AppCommandScope implements CommandScope {
  CameraDirector get director;
  MapCameraController get camera;
  TripEditor get tripEditor; // global : crée/liste les trips
  UserId? get currentUserId;

  /// L'aménité affichée la plus proche de [position], à moins de [within]
  /// pixels à l'écran : où poser un pin pour qu'il y soit lié. Null s'il n'y
  /// en a pas.
  PinPlace? poiNear(WorldOffset position, {required double within});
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

  /// Les tracés de ce voyage : le tracé en cours, et ceux qui sont gardés sur
  /// l'appareil. Tout ce qui les regarde est là-bas.
  SketchEditor<TripId> get sketchEditor;

  /// Ce qu'Annuler et Rétablir peuvent défaire et refaire dans ce voyage,
  /// tous éditeurs confondus.
  TripHistory get history;
  // RouteSpanFields? section(SpanId id);
}
