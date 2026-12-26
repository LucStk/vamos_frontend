// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/data/shared/geosearch/data/graphql/__generated__/geosearch_fields.data.gql.dart'
    as _i2;

class GRouteTraceData {
  const GRouteTraceData({
    required this.routeTrace,
    this.G__typename = 'Query',
  });

  factory GRouteTraceData.fromJson(Map<String, dynamic> json) {
    return GRouteTraceData(
      routeTrace: List<String>.from((json['routeTrace'] as List<dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<String> routeTrace;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeTrace'] = this.routeTrace.map((_$e) => _$e).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteTraceData copyWith({
    List<String>? routeTrace,
    String? G__typename,
  }) {
    return GRouteTraceData(
      routeTrace: routeTrace ?? this.routeTrace,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteTraceData &&
            _gqlUtils.listEquals(routeTrace, other.routeTrace) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(routeTrace), G__typename);
  }

  @override
  String toString() {
    return 'GRouteTraceData(routeTrace: $routeTrace, G__typename: $G__typename)';
  }
}

class GRouteStopsData {
  const GRouteStopsData({
    required this.routeStops,
    this.G__typename = 'Query',
  });

  factory GRouteStopsData.fromJson(Map<String, dynamic> json) {
    return GRouteStopsData(
      routeStops: (json['routeStops'] as List<dynamic>)
          .map((_$e) => GRouteStopsData_routeStops.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GRouteStopsData_routeStops> routeStops;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeStops'] =
        this.routeStops.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteStopsData copyWith({
    List<GRouteStopsData_routeStops>? routeStops,
    String? G__typename,
  }) {
    return GRouteStopsData(
      routeStops: routeStops ?? this.routeStops,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteStopsData &&
            _gqlUtils.listEquals(routeStops, other.routeStops) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(routeStops), G__typename);
  }

  @override
  String toString() {
    return 'GRouteStopsData(routeStops: $routeStops, G__typename: $G__typename)';
  }
}

class GRouteStopsData_routeStops {
  const GRouteStopsData_routeStops({
    this.name,
    required this.position,
    this.G__typename = 'RouteStop',
  });

  factory GRouteStopsData_routeStops.fromJson(Map<String, dynamic> json) {
    return GRouteStopsData_routeStops(
      name: json['name'] == null ? null : (json['name'] as String),
      position:
          _i1.GLatLngData.fromJson((json['position'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String? name;

  final _i1.GLatLngData position;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$nameValue = this.name;
    _$result['name'] = _$nameValue == null ? null : _$nameValue;
    _$result['position'] = this.position.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteStopsData_routeStops copyWith({
    String? name,
    bool nameIsSet = false,
    _i1.GLatLngData? position,
    String? G__typename,
  }) {
    return GRouteStopsData_routeStops(
      name: name != null || nameIsSet ? name : this.name,
      position: position ?? this.position,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteStopsData_routeStops &&
            name == other.name &&
            position == other.position &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, name, position, G__typename);
  }

  @override
  String toString() {
    return 'GRouteStopsData_routeStops(name: $name, position: $position, G__typename: $G__typename)';
  }
}

class GRoutesAtData {
  const GRoutesAtData({
    required this.routesAt,
    this.G__typename = 'Query',
  });

  factory GRoutesAtData.fromJson(Map<String, dynamic> json) {
    return GRoutesAtData(
      routesAt: (json['routesAt'] as List<dynamic>)
          .map((_$e) => _i2.GPlaceResultFieldsData.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<_i2.GPlaceResultFieldsData> routesAt;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routesAt'] = this.routesAt.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRoutesAtData copyWith({
    List<_i2.GPlaceResultFieldsData>? routesAt,
    String? G__typename,
  }) {
    return GRoutesAtData(
      routesAt: routesAt ?? this.routesAt,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRoutesAtData &&
            _gqlUtils.listEquals(routesAt, other.routesAt) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.listHash(routesAt), G__typename);
  }

  @override
  String toString() {
    return 'GRoutesAtData(routesAt: $routesAt, G__typename: $G__typename)';
  }
}
