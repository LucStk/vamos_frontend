// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GMapAnnotationsVars {
  const GMapAnnotationsVars({
    this.minLat = const Value.absent(),
    this.minLng = const Value.absent(),
    this.maxLat = const Value.absent(),
    this.maxLng = const Value.absent(),
    this.tripId = const Value.absent(),
    required this.mine,
  });

  factory GMapAnnotationsVars.fromJson(Map<String, dynamic> json) {
    return GMapAnnotationsVars(
      minLat: json.containsKey('minLat')
          ? Value.present(json['minLat'] == null
              ? null
              : (json['minLat'] as num).toDouble())
          : Value.absent(),
      minLng: json.containsKey('minLng')
          ? Value.present(json['minLng'] == null
              ? null
              : (json['minLng'] as num).toDouble())
          : Value.absent(),
      maxLat: json.containsKey('maxLat')
          ? Value.present(json['maxLat'] == null
              ? null
              : (json['maxLat'] as num).toDouble())
          : Value.absent(),
      maxLng: json.containsKey('maxLng')
          ? Value.present(json['maxLng'] == null
              ? null
              : (json['maxLng'] as num).toDouble())
          : Value.absent(),
      tripId: json.containsKey('tripId')
          ? Value.present(
              json['tripId'] == null ? null : (json['tripId'] as String))
          : Value.absent(),
      mine: (json['mine'] as bool),
    );
  }

  final Value<double> minLat;

  final Value<double> minLng;

  final Value<double> maxLat;

  final Value<double> maxLng;

  final Value<String> tripId;

  final bool mine;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$minLatValue = this.minLat;
    if (_$minLatValue.isPresent) {
      final _$minLatRequired = _$minLatValue.requireValue;
      _$result['minLat'] = _$minLatRequired == null ? null : _$minLatRequired;
    }
    final _$minLngValue = this.minLng;
    if (_$minLngValue.isPresent) {
      final _$minLngRequired = _$minLngValue.requireValue;
      _$result['minLng'] = _$minLngRequired == null ? null : _$minLngRequired;
    }
    final _$maxLatValue = this.maxLat;
    if (_$maxLatValue.isPresent) {
      final _$maxLatRequired = _$maxLatValue.requireValue;
      _$result['maxLat'] = _$maxLatRequired == null ? null : _$maxLatRequired;
    }
    final _$maxLngValue = this.maxLng;
    if (_$maxLngValue.isPresent) {
      final _$maxLngRequired = _$maxLngValue.requireValue;
      _$result['maxLng'] = _$maxLngRequired == null ? null : _$maxLngRequired;
    }
    final _$tripIdValue = this.tripId;
    if (_$tripIdValue.isPresent) {
      final _$tripIdRequired = _$tripIdValue.requireValue;
      _$result['tripId'] = _$tripIdRequired == null ? null : _$tripIdRequired;
    }
    final _$mineValue = this.mine;
    _$result['mine'] = _$mineValue;
    return _$result;
  }

  GMapAnnotationsVars copyWith({
    Value<double>? minLat,
    Value<double>? minLng,
    Value<double>? maxLat,
    Value<double>? maxLng,
    Value<String>? tripId,
    bool? mine,
  }) {
    return GMapAnnotationsVars(
      minLat: minLat ?? this.minLat,
      minLng: minLng ?? this.minLng,
      maxLat: maxLat ?? this.maxLat,
      maxLng: maxLng ?? this.maxLng,
      tripId: tripId ?? this.tripId,
      mine: mine ?? this.mine,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GMapAnnotationsVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GMapAnnotationsVars(minLat: $minLat, minLng: $minLng, maxLat: $maxLat, maxLng: $maxLng, tripId: $tripId, mine: $mine)';
  }
}
