// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GFetchRouteInsightsVars {
  const GFetchRouteInsightsVars({required this.tripId});

  factory GFetchRouteInsightsVars.fromJson(Map<String, dynamic> json) {
    return GFetchRouteInsightsVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GFetchRouteInsightsVars copyWith({String? tripId}) {
    return GFetchRouteInsightsVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchRouteInsightsVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchRouteInsightsVars(tripId: $tripId)';
  }
}

class GRecomputeRouteInsightsVars {
  const GRecomputeRouteInsightsVars({required this.tripId});

  factory GRecomputeRouteInsightsVars.fromJson(Map<String, dynamic> json) {
    return GRecomputeRouteInsightsVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GRecomputeRouteInsightsVars copyWith({String? tripId}) {
    return GRecomputeRouteInsightsVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRecomputeRouteInsightsVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRecomputeRouteInsightsVars(tripId: $tripId)';
  }
}

class GFetchLayerElevationVars {
  const GFetchLayerElevationVars({
    required this.tripId,
    required this.layerId,
  });

  factory GFetchLayerElevationVars.fromJson(Map<String, dynamic> json) {
    return GFetchLayerElevationVars(
      tripId: (json['tripId'] as String),
      layerId: (json['layerId'] as String),
    );
  }

  final String tripId;

  final String layerId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$layerIdValue = this.layerId;
    _$result['layerId'] = _$layerIdValue;
    return _$result;
  }

  GFetchLayerElevationVars copyWith({
    String? tripId,
    String? layerId,
  }) {
    return GFetchLayerElevationVars(
      tripId: tripId ?? this.tripId,
      layerId: layerId ?? this.layerId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchLayerElevationVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchLayerElevationVars(tripId: $tripId, layerId: $layerId)';
  }
}

class GFetchLayerWaysVars {
  const GFetchLayerWaysVars({
    required this.tripId,
    required this.layerId,
  });

  factory GFetchLayerWaysVars.fromJson(Map<String, dynamic> json) {
    return GFetchLayerWaysVars(
      tripId: (json['tripId'] as String),
      layerId: (json['layerId'] as String),
    );
  }

  final String tripId;

  final String layerId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$layerIdValue = this.layerId;
    _$result['layerId'] = _$layerIdValue;
    return _$result;
  }

  GFetchLayerWaysVars copyWith({
    String? tripId,
    String? layerId,
  }) {
    return GFetchLayerWaysVars(
      tripId: tripId ?? this.tripId,
      layerId: layerId ?? this.layerId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchLayerWaysVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchLayerWaysVars(tripId: $tripId, layerId: $layerId)';
  }
}
