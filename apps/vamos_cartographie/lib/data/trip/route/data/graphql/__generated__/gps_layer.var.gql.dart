// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GRecordGpsLayerVars {
  const GRecordGpsLayerVars({
    required this.tripId,
    required this.points,
  });

  factory GRecordGpsLayerVars.fromJson(Map<String, dynamic> json) {
    return GRecordGpsLayerVars(
      tripId: (json['tripId'] as String),
      points: (json['points'] as List<dynamic>)
          .map(
              (_$e) => _i1.GLatLngInput.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
    );
  }

  final String tripId;

  final List<_i1.GLatLngInput> points;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$pointsValue = this.points;
    _$result['points'] = _$pointsValue.map((_$e) => _$e.toJson()).toList();
    return _$result;
  }

  GRecordGpsLayerVars copyWith({
    String? tripId,
    List<_i1.GLatLngInput>? points,
  }) {
    return GRecordGpsLayerVars(
      tripId: tripId ?? this.tripId,
      points: points ?? this.points,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRecordGpsLayerVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRecordGpsLayerVars(tripId: $tripId, points: $points)';
  }
}

class GGpsConfrontationVars {
  const GGpsConfrontationVars({
    required this.tripId,
    required this.layerId,
  });

  factory GGpsConfrontationVars.fromJson(Map<String, dynamic> json) {
    return GGpsConfrontationVars(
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

  GGpsConfrontationVars copyWith({
    String? tripId,
    String? layerId,
  }) {
    return GGpsConfrontationVars(
      tripId: tripId ?? this.tripId,
      layerId: layerId ?? this.layerId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GGpsConfrontationVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GGpsConfrontationVars(tripId: $tripId, layerId: $layerId)';
  }
}

class GAdoptGpsDetourVars {
  const GAdoptGpsDetourVars({
    required this.tripId,
    required this.layerId,
    required this.index,
  });

  factory GAdoptGpsDetourVars.fromJson(Map<String, dynamic> json) {
    return GAdoptGpsDetourVars(
      tripId: (json['tripId'] as String),
      layerId: (json['layerId'] as String),
      index: (json['index'] as int),
    );
  }

  final String tripId;

  final String layerId;

  final int index;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$layerIdValue = this.layerId;
    _$result['layerId'] = _$layerIdValue;
    final _$indexValue = this.index;
    _$result['index'] = _$indexValue;
    return _$result;
  }

  GAdoptGpsDetourVars copyWith({
    String? tripId,
    String? layerId,
    int? index,
  }) {
    return GAdoptGpsDetourVars(
      tripId: tripId ?? this.tripId,
      layerId: layerId ?? this.layerId,
      index: index ?? this.index,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAdoptGpsDetourVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAdoptGpsDetourVars(tripId: $tripId, layerId: $layerId, index: $index)';
  }
}
