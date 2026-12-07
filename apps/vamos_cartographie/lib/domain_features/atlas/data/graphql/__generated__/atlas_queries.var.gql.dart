// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GTerritoryAtlasVars {
  const GTerritoryAtlasVars({this.version = const Value.absent()});

  factory GTerritoryAtlasVars.fromJson(Map<String, dynamic> json) {
    return GTerritoryAtlasVars(
        version: json.containsKey('version')
            ? Value.present(
                json['version'] == null ? null : (json['version'] as String))
            : Value.absent());
  }

  final Value<String> version;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$versionValue = this.version;
    if (_$versionValue.isPresent) {
      final _$versionRequired = _$versionValue.requireValue;
      _$result['version'] =
          _$versionRequired == null ? null : _$versionRequired;
    }
    return _$result;
  }

  GTerritoryAtlasVars copyWith({Value<String>? version}) {
    return GTerritoryAtlasVars(version: version ?? this.version);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryAtlasVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTerritoryAtlasVars(version: $version)';
  }
}

class GAtlasPlateVars {
  const GAtlasPlateVars({this.frame = const Value.absent()});

  factory GAtlasPlateVars.fromJson(Map<String, dynamic> json) {
    return GAtlasPlateVars(
        frame: json.containsKey('frame')
            ? Value.present(
                json['frame'] == null ? null : (json['frame'] as String))
            : Value.absent());
  }

  final Value<String> frame;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$frameValue = this.frame;
    if (_$frameValue.isPresent) {
      final _$frameRequired = _$frameValue.requireValue;
      _$result['frame'] = _$frameRequired == null ? null : _$frameRequired;
    }
    return _$result;
  }

  GAtlasPlateVars copyWith({Value<String>? frame}) {
    return GAtlasPlateVars(frame: frame ?? this.frame);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAtlasPlateVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAtlasPlateVars(frame: $frame)';
  }
}

class GTripsInTerritoriesVars {
  const GTripsInTerritoriesVars({
    required this.territories,
    this.filters = const Value.absent(),
    required this.offset,
    required this.limit,
  });

  factory GTripsInTerritoriesVars.fromJson(Map<String, dynamic> json) {
    return GTripsInTerritoriesVars(
      territories: List<String>.from((json['territories'] as List<dynamic>)),
      filters: json.containsKey('filters')
          ? Value.present(json['filters'] == null
              ? null
              : _i1.GTripDiscoveryFilters.fromJson(
                  (json['filters'] as Map<String, dynamic>)))
          : Value.absent(),
      offset: (json['offset'] as int),
      limit: (json['limit'] as int),
    );
  }

  final List<String> territories;

  final Value<_i1.GTripDiscoveryFilters> filters;

  final int offset;

  final int limit;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$territoriesValue = this.territories;
    _$result['territories'] = _$territoriesValue.map((_$e) => _$e).toList();
    final _$filtersValue = this.filters;
    if (_$filtersValue.isPresent) {
      final _$filtersRequired = _$filtersValue.requireValue;
      _$result['filters'] =
          _$filtersRequired == null ? null : _$filtersRequired.toJson();
    }
    final _$offsetValue = this.offset;
    _$result['offset'] = _$offsetValue;
    final _$limitValue = this.limit;
    _$result['limit'] = _$limitValue;
    return _$result;
  }

  GTripsInTerritoriesVars copyWith({
    List<String>? territories,
    Value<_i1.GTripDiscoveryFilters>? filters,
    int? offset,
    int? limit,
  }) {
    return GTripsInTerritoriesVars(
      territories: territories ?? this.territories,
      filters: filters ?? this.filters,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripsInTerritoriesVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTripsInTerritoriesVars(territories: $territories, filters: $filters, offset: $offset, limit: $limit)';
  }
}

class GSearchTerritoriesVars {
  const GSearchTerritoriesVars({
    required this.prefix,
    required this.limit,
  });

  factory GSearchTerritoriesVars.fromJson(Map<String, dynamic> json) {
    return GSearchTerritoriesVars(
      prefix: (json['prefix'] as String),
      limit: (json['limit'] as int),
    );
  }

  final String prefix;

  final int limit;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$prefixValue = this.prefix;
    _$result['prefix'] = _$prefixValue;
    final _$limitValue = this.limit;
    _$result['limit'] = _$limitValue;
    return _$result;
  }

  GSearchTerritoriesVars copyWith({
    String? prefix,
    int? limit,
  }) {
    return GSearchTerritoriesVars(
      prefix: prefix ?? this.prefix,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSearchTerritoriesVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSearchTerritoriesVars(prefix: $prefix, limit: $limit)';
  }
}
