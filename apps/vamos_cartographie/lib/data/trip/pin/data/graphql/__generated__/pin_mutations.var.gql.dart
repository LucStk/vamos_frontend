// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GCreatePinVars {
  const GCreatePinVars({
    required this.tripId,
    required this.latLng,
    this.title,
    this.poi = const Value.absent(),
  });

  factory GCreatePinVars.fromJson(Map<String, dynamic> json) {
    return GCreatePinVars(
      tripId: (json['tripId'] as String),
      latLng:
          _i1.GLatLngInput.fromJson((json['latLng'] as Map<String, dynamic>)),
      title: json['title'] == null ? null : (json['title'] as String),
      poi: json.containsKey('poi')
          ? Value.present(json['poi'] == null
              ? null
              : _i1.GPinPoiInput.fromJson(
                  (json['poi'] as Map<String, dynamic>)))
          : Value.absent(),
    );
  }

  final String tripId;

  final _i1.GLatLngInput latLng;

  final String? title;

  final Value<_i1.GPinPoiInput> poi;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$latLngValue = this.latLng;
    _$result['latLng'] = _$latLngValue.toJson();
    final _$titleValue = this.title;
    if (_$titleValue != null) {
      _$result['title'] = _$titleValue;
    }
    final _$poiValue = this.poi;
    if (_$poiValue.isPresent) {
      final _$poiRequired = _$poiValue.requireValue;
      _$result['poi'] = _$poiRequired == null ? null : _$poiRequired.toJson();
    }
    return _$result;
  }

  GCreatePinVars copyWith({
    String? tripId,
    _i1.GLatLngInput? latLng,
    String? title,
    bool titleIsSet = false,
    Value<_i1.GPinPoiInput>? poi,
  }) {
    return GCreatePinVars(
      tripId: tripId ?? this.tripId,
      latLng: latLng ?? this.latLng,
      title: title != null || titleIsSet ? title : this.title,
      poi: poi ?? this.poi,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCreatePinVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GCreatePinVars(tripId: $tripId, latLng: $latLng, title: $title, poi: $poi)';
  }
}

class GUpdatePinVars {
  const GUpdatePinVars({
    required this.id,
    this.title = const Value.absent(),
    this.location = const Value.absent(),
    this.description = const Value.absent(),
    this.kind = const Value.absent(),
    this.poi = const Value.absent(),
  });

  factory GUpdatePinVars.fromJson(Map<String, dynamic> json) {
    return GUpdatePinVars(
      id: (json['id'] as String),
      title: json.containsKey('title')
          ? Value.present(
              json['title'] == null ? null : (json['title'] as String))
          : Value.absent(),
      location: json.containsKey('location')
          ? Value.present(json['location'] == null
              ? null
              : _i1.GLatLngInput.fromJson(
                  (json['location'] as Map<String, dynamic>)))
          : Value.absent(),
      description: json.containsKey('description')
          ? Value.present(json['description'] == null
              ? null
              : (json['description'] as String))
          : Value.absent(),
      kind: json.containsKey('kind')
          ? Value.present(json['kind'] == null
              ? null
              : _i1.GWaypointKind.fromJson((json['kind'] as String)))
          : Value.absent(),
      poi: json.containsKey('poi')
          ? Value.present(json['poi'] == null
              ? null
              : _i1.GPinPoiInput.fromJson(
                  (json['poi'] as Map<String, dynamic>)))
          : Value.absent(),
    );
  }

  final String id;

  final Value<String> title;

  final Value<_i1.GLatLngInput> location;

  final Value<String> description;

  final Value<_i1.GWaypointKind> kind;

  final Value<_i1.GPinPoiInput> poi;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    final _$titleValue = this.title;
    if (_$titleValue.isPresent) {
      final _$titleRequired = _$titleValue.requireValue;
      _$result['title'] = _$titleRequired == null ? null : _$titleRequired;
    }
    final _$locationValue = this.location;
    if (_$locationValue.isPresent) {
      final _$locationRequired = _$locationValue.requireValue;
      _$result['location'] =
          _$locationRequired == null ? null : _$locationRequired.toJson();
    }
    final _$descriptionValue = this.description;
    if (_$descriptionValue.isPresent) {
      final _$descriptionRequired = _$descriptionValue.requireValue;
      _$result['description'] =
          _$descriptionRequired == null ? null : _$descriptionRequired;
    }
    final _$kindValue = this.kind;
    if (_$kindValue.isPresent) {
      final _$kindRequired = _$kindValue.requireValue;
      _$result['kind'] =
          _$kindRequired == null ? null : _$kindRequired.toJson();
    }
    final _$poiValue = this.poi;
    if (_$poiValue.isPresent) {
      final _$poiRequired = _$poiValue.requireValue;
      _$result['poi'] = _$poiRequired == null ? null : _$poiRequired.toJson();
    }
    return _$result;
  }

  GUpdatePinVars copyWith({
    String? id,
    Value<String>? title,
    Value<_i1.GLatLngInput>? location,
    Value<String>? description,
    Value<_i1.GWaypointKind>? kind,
    Value<_i1.GPinPoiInput>? poi,
  }) {
    return GUpdatePinVars(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      description: description ?? this.description,
      kind: kind ?? this.kind,
      poi: poi ?? this.poi,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GUpdatePinVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GUpdatePinVars(id: $id, title: $title, location: $location, description: $description, kind: $kind, poi: $poi)';
  }
}

class GDeletePinVars {
  const GDeletePinVars({required this.id});

  factory GDeletePinVars.fromJson(Map<String, dynamic> json) {
    return GDeletePinVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GDeletePinVars copyWith({String? id}) {
    return GDeletePinVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeletePinVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDeletePinVars(id: $id)';
  }
}

class GPinToWaypointVars {
  const GPinToWaypointVars({required this.id});

  factory GPinToWaypointVars.fromJson(Map<String, dynamic> json) {
    return GPinToWaypointVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GPinToWaypointVars copyWith({String? id}) {
    return GPinToWaypointVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPinToWaypointVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GPinToWaypointVars(id: $id)';
  }
}

class GWaypointToPinVars {
  const GWaypointToPinVars({required this.id});

  factory GWaypointToPinVars.fromJson(Map<String, dynamic> json) {
    return GWaypointToPinVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GWaypointToPinVars copyWith({String? id}) {
    return GWaypointToPinVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GWaypointToPinVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GWaypointToPinVars(id: $id)';
  }
}
