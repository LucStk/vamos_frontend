// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i2;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;

abstract class GPinDetails {
  String get id;
  String get title;
  _i1.GWaypointKind? get kind;
  String? get layer;
  String get description;
  _i2.GLatLng get location;
  String get G__typename;
}

class GPinDetailsData implements GPinDetails {
  const GPinDetailsData({
    required this.id,
    required this.title,
    this.kind,
    this.layer,
    required this.description,
    required this.location,
    this.G__typename = 'PinType',
  });

  factory GPinDetailsData.fromJson(Map<String, dynamic> json) {
    return GPinDetailsData(
      id: (json['id'] as String),
      title: (json['title'] as String),
      kind: json['kind'] == null
          ? null
          : _i1.GWaypointKind.fromJson((json['kind'] as String)),
      layer: json['layer'] == null ? null : (json['layer'] as String),
      description: (json['description'] as String),
      location:
          _i2.GLatLngData.fromJson((json['location'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String title;

  final _i1.GWaypointKind? kind;

  final String? layer;

  final String description;

  final _i2.GLatLngData location;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['title'] = this.title;
    final _$kindValue = this.kind;
    _$result['kind'] = _$kindValue == null ? null : _$kindValue.toJson();
    final _$layerValue = this.layer;
    _$result['layer'] = _$layerValue == null ? null : _$layerValue;
    _$result['description'] = this.description;
    _$result['location'] = this.location.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPinDetailsData copyWith({
    String? id,
    String? title,
    _i1.GWaypointKind? kind,
    bool kindIsSet = false,
    String? layer,
    bool layerIsSet = false,
    String? description,
    _i2.GLatLngData? location,
    String? G__typename,
  }) {
    return GPinDetailsData(
      id: id ?? this.id,
      title: title ?? this.title,
      kind: kind != null || kindIsSet ? kind : this.kind,
      layer: layer != null || layerIsSet ? layer : this.layer,
      description: description ?? this.description,
      location: location ?? this.location,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPinDetailsData &&
            id == other.id &&
            title == other.title &&
            kind == other.kind &&
            layer == other.layer &&
            description == other.description &&
            location == other.location &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, kind, layer, description,
        location, G__typename);
  }

  @override
  String toString() {
    return 'GPinDetailsData(id: $id, title: $title, kind: $kind, layer: $layer, description: $description, location: $location, G__typename: $G__typename)';
  }
}
