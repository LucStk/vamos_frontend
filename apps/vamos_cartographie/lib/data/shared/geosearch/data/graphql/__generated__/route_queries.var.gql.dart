// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GRouteTraceVars {
  const GRouteTraceVars({required this.id});

  factory GRouteTraceVars.fromJson(Map<String, dynamic> json) {
    return GRouteTraceVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GRouteTraceVars copyWith({String? id}) {
    return GRouteTraceVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteTraceVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteTraceVars(id: $id)';
  }
}

class GRouteStopsVars {
  const GRouteStopsVars({required this.id});

  factory GRouteStopsVars.fromJson(Map<String, dynamic> json) {
    return GRouteStopsVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GRouteStopsVars copyWith({String? id}) {
    return GRouteStopsVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteStopsVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteStopsVars(id: $id)';
  }
}

class GRoutesAtVars {
  const GRoutesAtVars({
    required this.position,
    required this.kind,
    required this.radiusM,
  });

  factory GRoutesAtVars.fromJson(Map<String, dynamic> json) {
    return GRoutesAtVars(
      position:
          _i1.GLatLngInput.fromJson((json['position'] as Map<String, dynamic>)),
      kind: _i1.GRouteKind.fromJson((json['kind'] as String)),
      radiusM: (json['radiusM'] as num).toDouble(),
    );
  }

  final _i1.GLatLngInput position;

  final _i1.GRouteKind kind;

  final double radiusM;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$positionValue = this.position;
    _$result['position'] = _$positionValue.toJson();
    final _$kindValue = this.kind;
    _$result['kind'] = _$kindValue.toJson();
    final _$radiusMValue = this.radiusM;
    _$result['radiusM'] = _$radiusMValue;
    return _$result;
  }

  GRoutesAtVars copyWith({
    _i1.GLatLngInput? position,
    _i1.GRouteKind? kind,
    double? radiusM,
  }) {
    return GRoutesAtVars(
      position: position ?? this.position,
      kind: kind ?? this.kind,
      radiusM: radiusM ?? this.radiusM,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRoutesAtVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRoutesAtVars(position: $position, kind: $kind, radiusM: $radiusM)';
  }
}
