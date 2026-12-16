// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GPointsOfInterestData {
  const GPointsOfInterestData({
    required this.pointsOfInterest,
    this.G__typename = 'Query',
  });

  factory GPointsOfInterestData.fromJson(Map<String, dynamic> json) {
    return GPointsOfInterestData(
      pointsOfInterest: GPointsOfInterestData_pointsOfInterest.fromJson(
          (json['pointsOfInterest'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GPointsOfInterestData_pointsOfInterest pointsOfInterest;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['pointsOfInterest'] = this.pointsOfInterest.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPointsOfInterestData copyWith({
    GPointsOfInterestData_pointsOfInterest? pointsOfInterest,
    String? G__typename,
  }) {
    return GPointsOfInterestData(
      pointsOfInterest: pointsOfInterest ?? this.pointsOfInterest,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPointsOfInterestData &&
            pointsOfInterest == other.pointsOfInterest &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, pointsOfInterest, G__typename);
  }

  @override
  String toString() {
    return 'GPointsOfInterestData(pointsOfInterest: $pointsOfInterest, G__typename: $G__typename)';
  }
}

class GPointsOfInterestData_pointsOfInterest {
  const GPointsOfInterestData_pointsOfInterest({
    required this.truncated,
    required this.points,
    this.G__typename = 'PointsOfInterestResponse',
  });

  factory GPointsOfInterestData_pointsOfInterest.fromJson(
      Map<String, dynamic> json) {
    return GPointsOfInterestData_pointsOfInterest(
      truncated: (json['truncated'] as bool),
      points: (json['points'] as List<dynamic>)
          .map((_$e) => GPointsOfInterestData_pointsOfInterest_points.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool truncated;

  final List<GPointsOfInterestData_pointsOfInterest_points> points;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['truncated'] = this.truncated;
    _$result['points'] = this.points.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPointsOfInterestData_pointsOfInterest copyWith({
    bool? truncated,
    List<GPointsOfInterestData_pointsOfInterest_points>? points,
    String? G__typename,
  }) {
    return GPointsOfInterestData_pointsOfInterest(
      truncated: truncated ?? this.truncated,
      points: points ?? this.points,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPointsOfInterestData_pointsOfInterest &&
            truncated == other.truncated &&
            _gqlUtils.listEquals(points, other.points) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, truncated, _gqlUtils.listHash(points), G__typename);
  }

  @override
  String toString() {
    return 'GPointsOfInterestData_pointsOfInterest(truncated: $truncated, points: $points, G__typename: $G__typename)';
  }
}

class GPointsOfInterestData_pointsOfInterest_points {
  const GPointsOfInterestData_pointsOfInterest_points({
    required this.id,
    required this.category,
    this.name,
    required this.position,
    this.G__typename = 'PointOfInterest',
  });

  factory GPointsOfInterestData_pointsOfInterest_points.fromJson(
      Map<String, dynamic> json) {
    return GPointsOfInterestData_pointsOfInterest_points(
      id: (json['id'] as String),
      category: (json['category'] as String),
      name: json['name'] == null ? null : (json['name'] as String),
      position:
          _i1.GLatLngData.fromJson((json['position'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String category;

  final String? name;

  final _i1.GLatLngData position;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['category'] = this.category;
    final _$nameValue = this.name;
    _$result['name'] = _$nameValue == null ? null : _$nameValue;
    _$result['position'] = this.position.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPointsOfInterestData_pointsOfInterest_points copyWith({
    String? id,
    String? category,
    String? name,
    bool nameIsSet = false,
    _i1.GLatLngData? position,
    String? G__typename,
  }) {
    return GPointsOfInterestData_pointsOfInterest_points(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name != null || nameIsSet ? name : this.name,
      position: position ?? this.position,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPointsOfInterestData_pointsOfInterest_points &&
            id == other.id &&
            category == other.category &&
            name == other.name &&
            position == other.position &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, category, name, position, G__typename);
  }

  @override
  String toString() {
    return 'GPointsOfInterestData_pointsOfInterest_points(id: $id, category: $category, name: $name, position: $position, G__typename: $G__typename)';
  }
}
