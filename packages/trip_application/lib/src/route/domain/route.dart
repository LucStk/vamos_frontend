import 'package:domain_core/domain_core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route_source.dart';
import 'package:trip_application/src/trip/trip.dart';

part 'route.freezed.dart';

sealed class RouteFields implements HasId {
  List<LatLng> get geometry;
  MapLatLngBounds? get bounds;
  LatLng get startPoint;

  /// Les calques dont la route est faite ; null si elle ne les garde pas en
  /// référence.
  RouteSource? get source;
  @override
  TripId get id;
}

@freezed
abstract class RouteRemoteModel with _$RouteRemoteModel implements RouteFields {
  const factory RouteRemoteModel({
    required TripId id,
    required List<LatLng> geometry,
    required LatLng startPoint,
    MapLatLngBounds? bounds,
    RouteSource? source,
  }) = _RouteRemoteModel;

  const RouteRemoteModel._();

  factory RouteRemoteModel.fromFields(RouteFields fields) {
    return RouteRemoteModel(
      id: fields.id,
      startPoint: fields.startPoint,
      bounds: fields.bounds,
      geometry: fields.geometry,
      source: fields.source,
    );
  }
}

@freezed
abstract class RoutePatchModel
    with _$RoutePatchModel
    implements Patch<RouteRemoteModel>, RouteFields {
  @Implements<Patch<RouteRemoteModel>>()
  const factory RoutePatchModel.internal({
    required List<LatLng> geometry,
    required TripId id,
    required LatLng startPoint,
    MapLatLngBounds? bounds,
    RouteSource? source,
    @Default(false) bool recomputing,
    Object? error,
  }) = _RoutePatchModel;

  const RoutePatchModel._();

  factory RoutePatchModel.fromFields(
    RouteFields fields, {
    bool recomputing = false,
    Object? error,
  }) {
    return RoutePatchModel.internal(
      id: fields.id,
      startPoint: fields.startPoint,
      geometry: fields.geometry,
      bounds: fields.bounds,
      source: fields.source,
      recomputing: recomputing,
      error: error,
    );
  }

  factory RoutePatchModel({
    required TripId id,
    required List<LatLng> geometry,
    required LatLng startPoint,
    bool recomputing = false,
    Object? error,
    MobilityType mobilityType = MobilityType.bike,
  }) {
    return RoutePatchModel.internal(
      id: id,
      startPoint: startPoint,
      geometry: geometry,
      recomputing: recomputing,
      error: error,
    );
  }
}
