// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GCreateMapAnnotationVars {
  const GCreateMapAnnotationVars({required this.input});

  factory GCreateMapAnnotationVars.fromJson(Map<String, dynamic> json) {
    return GCreateMapAnnotationVars(
        input: _i1.GCreateMapAnnotationInput.fromJson(
            (json['input'] as Map<String, dynamic>)));
  }

  final _i1.GCreateMapAnnotationInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GCreateMapAnnotationVars copyWith({_i1.GCreateMapAnnotationInput? input}) {
    return GCreateMapAnnotationVars(input: input ?? this.input);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCreateMapAnnotationVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GCreateMapAnnotationVars(input: $input)';
  }
}

class GUpdateMapAnnotationVars {
  const GUpdateMapAnnotationVars({
    required this.id,
    this.annotationType = const Value.absent(),
    this.description = const Value.absent(),
  });

  factory GUpdateMapAnnotationVars.fromJson(Map<String, dynamic> json) {
    return GUpdateMapAnnotationVars(
      id: (json['id'] as String),
      annotationType: json.containsKey('annotationType')
          ? Value.present(json['annotationType'] == null
              ? null
              : _i1.GAnnotationType.fromJson(
                  (json['annotationType'] as String)))
          : Value.absent(),
      description: json.containsKey('description')
          ? Value.present(json['description'] == null
              ? null
              : (json['description'] as String))
          : Value.absent(),
    );
  }

  final String id;

  final Value<_i1.GAnnotationType> annotationType;

  final Value<String> description;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    final _$annotationTypeValue = this.annotationType;
    if (_$annotationTypeValue.isPresent) {
      final _$annotationTypeRequired = _$annotationTypeValue.requireValue;
      _$result['annotationType'] = _$annotationTypeRequired == null
          ? null
          : _$annotationTypeRequired.toJson();
    }
    final _$descriptionValue = this.description;
    if (_$descriptionValue.isPresent) {
      final _$descriptionRequired = _$descriptionValue.requireValue;
      _$result['description'] =
          _$descriptionRequired == null ? null : _$descriptionRequired;
    }
    return _$result;
  }

  GUpdateMapAnnotationVars copyWith({
    String? id,
    Value<_i1.GAnnotationType>? annotationType,
    Value<String>? description,
  }) {
    return GUpdateMapAnnotationVars(
      id: id ?? this.id,
      annotationType: annotationType ?? this.annotationType,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GUpdateMapAnnotationVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GUpdateMapAnnotationVars(id: $id, annotationType: $annotationType, description: $description)';
  }
}

class GDeleteMapAnnotationVars {
  const GDeleteMapAnnotationVars({required this.id});

  factory GDeleteMapAnnotationVars.fromJson(Map<String, dynamic> json) {
    return GDeleteMapAnnotationVars(id: (json['id'] as String));
  }

  final String id;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    return _$result;
  }

  GDeleteMapAnnotationVars copyWith({String? id}) {
    return GDeleteMapAnnotationVars(id: id ?? this.id);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteMapAnnotationVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDeleteMapAnnotationVars(id: $id)';
  }
}
