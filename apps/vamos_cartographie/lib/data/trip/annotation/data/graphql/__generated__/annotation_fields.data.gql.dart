// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i2;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GAnnotationDetails {
  String get id;
  _i1.GAnnotationType get annotationType;
  String get description;
  String get geometryType;
  String? get tripId;
  String get creatorId;
  _i2.GLatLng? get point;
  List<_i2.GLatLng>? get line;
  String get G__typename;
}

class GAnnotationDetailsData implements GAnnotationDetails {
  const GAnnotationDetailsData({
    required this.id,
    required this.annotationType,
    required this.description,
    required this.geometryType,
    this.tripId,
    required this.creatorId,
    this.point,
    this.line,
    this.G__typename = 'MapAnnotationType',
  });

  factory GAnnotationDetailsData.fromJson(Map<String, dynamic> json) {
    return GAnnotationDetailsData(
      id: (json['id'] as String),
      annotationType:
          _i1.GAnnotationType.fromJson((json['annotationType'] as String)),
      description: (json['description'] as String),
      geometryType: (json['geometryType'] as String),
      tripId: json['tripId'] == null ? null : (json['tripId'] as String),
      creatorId: (json['creatorId'] as String),
      point: json['point'] == null
          ? null
          : _i2.GLatLngData.fromJson((json['point'] as Map<String, dynamic>)),
      line: json['line'] == null
          ? null
          : (json['line'] as List<dynamic>)
              .map((_$e) =>
                  _i2.GLatLngData.fromJson((_$e as Map<String, dynamic>)))
              .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final _i1.GAnnotationType annotationType;

  final String description;

  final String geometryType;

  final String? tripId;

  final String creatorId;

  final _i2.GLatLngData? point;

  final List<_i2.GLatLngData>? line;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['annotationType'] = this.annotationType.toJson();
    _$result['description'] = this.description;
    _$result['geometryType'] = this.geometryType;
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue == null ? null : _$tripIdValue;
    _$result['creatorId'] = this.creatorId;
    final _$pointValue = this.point;
    _$result['point'] = _$pointValue == null ? null : _$pointValue.toJson();
    final _$lineValue = this.line;
    _$result['line'] = _$lineValue == null
        ? null
        : _$lineValue.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAnnotationDetailsData copyWith({
    String? id,
    _i1.GAnnotationType? annotationType,
    String? description,
    String? geometryType,
    String? tripId,
    bool tripIdIsSet = false,
    String? creatorId,
    _i2.GLatLngData? point,
    bool pointIsSet = false,
    List<_i2.GLatLngData>? line,
    bool lineIsSet = false,
    String? G__typename,
  }) {
    return GAnnotationDetailsData(
      id: id ?? this.id,
      annotationType: annotationType ?? this.annotationType,
      description: description ?? this.description,
      geometryType: geometryType ?? this.geometryType,
      tripId: tripId != null || tripIdIsSet ? tripId : this.tripId,
      creatorId: creatorId ?? this.creatorId,
      point: point != null || pointIsSet ? point : this.point,
      line: line != null || lineIsSet ? line : this.line,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAnnotationDetailsData &&
            id == other.id &&
            annotationType == other.annotationType &&
            description == other.description &&
            geometryType == other.geometryType &&
            tripId == other.tripId &&
            creatorId == other.creatorId &&
            point == other.point &&
            _gqlUtils.listEquals(line, other.line) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        annotationType,
        description,
        geometryType,
        tripId,
        creatorId,
        point,
        _gqlUtils.listHash(line),
        G__typename);
  }

  @override
  String toString() {
    return 'GAnnotationDetailsData(id: $id, annotationType: $annotationType, description: $description, geometryType: $geometryType, tripId: $tripId, creatorId: $creatorId, point: $point, line: $line, G__typename: $G__typename)';
  }
}
