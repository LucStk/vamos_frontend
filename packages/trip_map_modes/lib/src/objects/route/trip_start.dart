import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_application/trip_application.dart';
import 'package:map_engine/map_engine.dart';

/// Un point d'origine : avec route (MapTripStart) ou sans (MapTmpOrigin).
abstract interface class MapRouteOrigin implements MapObject {}

final class MapTripStart extends RouteElements implements MapRouteOrigin {
  final TripId tripId;
  MapTripStart(this.tripId);
  @override
  bool get isDraggable => true;

  @override
  bool operator ==(Object other) => other is MapTripStart;
  @override
  int get hashCode => (MapTripStart).hashCode;
}

final class MapTmpOrigin extends MapObject implements MapRouteOrigin {
  MapTmpOrigin();
  @override
  bool get isDraggable => true;

  @override
  bool operator ==(Object other) => other is MapTmpOrigin;
  @override
  int get hashCode => (MapTmpOrigin).hashCode;
}
