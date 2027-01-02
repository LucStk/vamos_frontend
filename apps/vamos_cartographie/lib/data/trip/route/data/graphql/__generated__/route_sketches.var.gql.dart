// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GFetchRouteSketchesVars {
  const GFetchRouteSketchesVars({required this.tripId});

  factory GFetchRouteSketchesVars.fromJson(Map<String, dynamic> json) {
    return GFetchRouteSketchesVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GFetchRouteSketchesVars copyWith({String? tripId}) {
    return GFetchRouteSketchesVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchRouteSketchesVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchRouteSketchesVars(tripId: $tripId)';
  }
}

class GSaveRouteSketchVars {
  const GSaveRouteSketchVars({
    required this.tripId,
    required this.sketch,
  });

  factory GSaveRouteSketchVars.fromJson(Map<String, dynamic> json) {
    return GSaveRouteSketchVars(
      tripId: (json['tripId'] as String),
      sketch: _i1.GRouteSketchInput.fromJson(
          (json['sketch'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GRouteSketchInput sketch;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$sketchValue = this.sketch;
    _$result['sketch'] = _$sketchValue.toJson();
    return _$result;
  }

  GSaveRouteSketchVars copyWith({
    String? tripId,
    _i1.GRouteSketchInput? sketch,
  }) {
    return GSaveRouteSketchVars(
      tripId: tripId ?? this.tripId,
      sketch: sketch ?? this.sketch,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSaveRouteSketchVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSaveRouteSketchVars(tripId: $tripId, sketch: $sketch)';
  }
}

class GFetchLayerFoldersVars {
  const GFetchLayerFoldersVars({required this.tripId});

  factory GFetchLayerFoldersVars.fromJson(Map<String, dynamic> json) {
    return GFetchLayerFoldersVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GFetchLayerFoldersVars copyWith({String? tripId}) {
    return GFetchLayerFoldersVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchLayerFoldersVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchLayerFoldersVars(tripId: $tripId)';
  }
}

class GArrangeRouteSketchesVars {
  const GArrangeRouteSketchesVars({
    required this.tripId,
    required this.order,
    required this.hidden,
    this.folders = const Value.absent(),
  });

  factory GArrangeRouteSketchesVars.fromJson(Map<String, dynamic> json) {
    return GArrangeRouteSketchesVars(
      tripId: (json['tripId'] as String),
      order: List<String>.from((json['order'] as List<dynamic>)),
      hidden: List<String>.from((json['hidden'] as List<dynamic>)),
      folders: json.containsKey('folders')
          ? Value.present(
              json['folders'] == null ? null : (json['folders'] as Object))
          : Value.absent(),
    );
  }

  final String tripId;

  final List<String> order;

  final List<String> hidden;

  final Value<Object> folders;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$orderValue = this.order;
    _$result['order'] = _$orderValue.map((_$e) => _$e).toList();
    final _$hiddenValue = this.hidden;
    _$result['hidden'] = _$hiddenValue.map((_$e) => _$e).toList();
    final _$foldersValue = this.folders;
    if (_$foldersValue.isPresent) {
      final _$foldersRequired = _$foldersValue.requireValue;
      _$result['folders'] =
          _$foldersRequired == null ? null : _$foldersRequired;
    }
    return _$result;
  }

  GArrangeRouteSketchesVars copyWith({
    String? tripId,
    List<String>? order,
    List<String>? hidden,
    Value<Object>? folders,
  }) {
    return GArrangeRouteSketchesVars(
      tripId: tripId ?? this.tripId,
      order: order ?? this.order,
      hidden: hidden ?? this.hidden,
      folders: folders ?? this.folders,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GArrangeRouteSketchesVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GArrangeRouteSketchesVars(tripId: $tripId, order: $order, hidden: $hidden, folders: $folders)';
  }
}

class GDeleteRouteSketchVars {
  const GDeleteRouteSketchVars({
    required this.tripId,
    required this.sketchId,
  });

  factory GDeleteRouteSketchVars.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteSketchVars(
      tripId: (json['tripId'] as String),
      sketchId: (json['sketchId'] as String),
    );
  }

  final String tripId;

  final String sketchId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$sketchIdValue = this.sketchId;
    _$result['sketchId'] = _$sketchIdValue;
    return _$result;
  }

  GDeleteRouteSketchVars copyWith({
    String? tripId,
    String? sketchId,
  }) {
    return GDeleteRouteSketchVars(
      tripId: tripId ?? this.tripId,
      sketchId: sketchId ?? this.sketchId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteSketchVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDeleteRouteSketchVars(tripId: $tripId, sketchId: $sketchId)';
  }
}

class GAddOfficialRouteLayerVars {
  const GAddOfficialRouteLayerVars({
    required this.tripId,
    required this.routeId,
  });

  factory GAddOfficialRouteLayerVars.fromJson(Map<String, dynamic> json) {
    return GAddOfficialRouteLayerVars(
      tripId: (json['tripId'] as String),
      routeId: (json['routeId'] as String),
    );
  }

  final String tripId;

  final String routeId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$routeIdValue = this.routeId;
    _$result['routeId'] = _$routeIdValue;
    return _$result;
  }

  GAddOfficialRouteLayerVars copyWith({
    String? tripId,
    String? routeId,
  }) {
    return GAddOfficialRouteLayerVars(
      tripId: tripId ?? this.tripId,
      routeId: routeId ?? this.routeId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddOfficialRouteLayerVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAddOfficialRouteLayerVars(tripId: $tripId, routeId: $routeId)';
  }
}

class GRouteLayerVars {
  const GRouteLayerVars({
    required this.tripId,
    required this.input,
  });

  factory GRouteLayerVars.fromJson(Map<String, dynamic> json) {
    return GRouteLayerVars(
      tripId: (json['tripId'] as String),
      input: _i1.GRouteLayerInput.fromJson(
          (json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GRouteLayerInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GRouteLayerVars copyWith({
    String? tripId,
    _i1.GRouteLayerInput? input,
  }) {
    return GRouteLayerVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteLayerVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteLayerVars(tripId: $tripId, input: $input)';
  }
}

class GFetchRouteCompositionsVars {
  const GFetchRouteCompositionsVars({required this.tripId});

  factory GFetchRouteCompositionsVars.fromJson(Map<String, dynamic> json) {
    return GFetchRouteCompositionsVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GFetchRouteCompositionsVars copyWith({String? tripId}) {
    return GFetchRouteCompositionsVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchRouteCompositionsVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFetchRouteCompositionsVars(tripId: $tripId)';
  }
}

class GSaveRouteCompositionVars {
  const GSaveRouteCompositionVars({
    required this.tripId,
    required this.composition,
  });

  factory GSaveRouteCompositionVars.fromJson(Map<String, dynamic> json) {
    return GSaveRouteCompositionVars(
      tripId: (json['tripId'] as String),
      composition: _i1.GRouteCompositionInput.fromJson(
          (json['composition'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GRouteCompositionInput composition;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$compositionValue = this.composition;
    _$result['composition'] = _$compositionValue.toJson();
    return _$result;
  }

  GSaveRouteCompositionVars copyWith({
    String? tripId,
    _i1.GRouteCompositionInput? composition,
  }) {
    return GSaveRouteCompositionVars(
      tripId: tripId ?? this.tripId,
      composition: composition ?? this.composition,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSaveRouteCompositionVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSaveRouteCompositionVars(tripId: $tripId, composition: $composition)';
  }
}

class GDeleteRouteCompositionVars {
  const GDeleteRouteCompositionVars({
    required this.tripId,
    required this.compositionId,
  });

  factory GDeleteRouteCompositionVars.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteCompositionVars(
      tripId: (json['tripId'] as String),
      compositionId: (json['compositionId'] as String),
    );
  }

  final String tripId;

  final String compositionId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$compositionIdValue = this.compositionId;
    _$result['compositionId'] = _$compositionIdValue;
    return _$result;
  }

  GDeleteRouteCompositionVars copyWith({
    String? tripId,
    String? compositionId,
  }) {
    return GDeleteRouteCompositionVars(
      tripId: tripId ?? this.tripId,
      compositionId: compositionId ?? this.compositionId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteCompositionVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDeleteRouteCompositionVars(tripId: $tripId, compositionId: $compositionId)';
  }
}

class GFollowRouteCompositionVars {
  const GFollowRouteCompositionVars({
    required this.tripId,
    this.compositionId = const Value.absent(),
  });

  factory GFollowRouteCompositionVars.fromJson(Map<String, dynamic> json) {
    return GFollowRouteCompositionVars(
      tripId: (json['tripId'] as String),
      compositionId: json.containsKey('compositionId')
          ? Value.present(json['compositionId'] == null
              ? null
              : (json['compositionId'] as String))
          : Value.absent(),
    );
  }

  final String tripId;

  final Value<String> compositionId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$compositionIdValue = this.compositionId;
    if (_$compositionIdValue.isPresent) {
      final _$compositionIdRequired = _$compositionIdValue.requireValue;
      _$result['compositionId'] =
          _$compositionIdRequired == null ? null : _$compositionIdRequired;
    }
    return _$result;
  }

  GFollowRouteCompositionVars copyWith({
    String? tripId,
    Value<String>? compositionId,
  }) {
    return GFollowRouteCompositionVars(
      tripId: tripId ?? this.tripId,
      compositionId: compositionId ?? this.compositionId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFollowRouteCompositionVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GFollowRouteCompositionVars(tripId: $tripId, compositionId: $compositionId)';
  }
}
