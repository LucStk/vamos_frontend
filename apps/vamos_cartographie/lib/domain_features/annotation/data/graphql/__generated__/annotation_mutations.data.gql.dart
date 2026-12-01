// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/domain_features/annotation/data/graphql/__generated__/annotation_fields.data.gql.dart'
    as _i1;

class GCreateMapAnnotationData {
  const GCreateMapAnnotationData({
    required this.createMapAnnotation,
    this.G__typename = 'Mutation',
  });

  factory GCreateMapAnnotationData.fromJson(Map<String, dynamic> json) {
    return GCreateMapAnnotationData(
      createMapAnnotation: _i1.GAnnotationDetailsData.fromJson(
          (json['createMapAnnotation'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GAnnotationDetailsData createMapAnnotation;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['createMapAnnotation'] = this.createMapAnnotation.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GCreateMapAnnotationData copyWith({
    _i1.GAnnotationDetailsData? createMapAnnotation,
    String? G__typename,
  }) {
    return GCreateMapAnnotationData(
      createMapAnnotation: createMapAnnotation ?? this.createMapAnnotation,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCreateMapAnnotationData &&
            createMapAnnotation == other.createMapAnnotation &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, createMapAnnotation, G__typename);
  }

  @override
  String toString() {
    return 'GCreateMapAnnotationData(createMapAnnotation: $createMapAnnotation, G__typename: $G__typename)';
  }
}

class GUpdateMapAnnotationData {
  const GUpdateMapAnnotationData({
    required this.updateMapAnnotation,
    this.G__typename = 'Mutation',
  });

  factory GUpdateMapAnnotationData.fromJson(Map<String, dynamic> json) {
    return GUpdateMapAnnotationData(
      updateMapAnnotation: _i1.GAnnotationDetailsData.fromJson(
          (json['updateMapAnnotation'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GAnnotationDetailsData updateMapAnnotation;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['updateMapAnnotation'] = this.updateMapAnnotation.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GUpdateMapAnnotationData copyWith({
    _i1.GAnnotationDetailsData? updateMapAnnotation,
    String? G__typename,
  }) {
    return GUpdateMapAnnotationData(
      updateMapAnnotation: updateMapAnnotation ?? this.updateMapAnnotation,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GUpdateMapAnnotationData &&
            updateMapAnnotation == other.updateMapAnnotation &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, updateMapAnnotation, G__typename);
  }

  @override
  String toString() {
    return 'GUpdateMapAnnotationData(updateMapAnnotation: $updateMapAnnotation, G__typename: $G__typename)';
  }
}

class GDeleteMapAnnotationData {
  const GDeleteMapAnnotationData({
    required this.deleteMapAnnotation,
    this.G__typename = 'Mutation',
  });

  factory GDeleteMapAnnotationData.fromJson(Map<String, dynamic> json) {
    return GDeleteMapAnnotationData(
      deleteMapAnnotation: (json['deleteMapAnnotation'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool deleteMapAnnotation;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['deleteMapAnnotation'] = this.deleteMapAnnotation;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDeleteMapAnnotationData copyWith({
    bool? deleteMapAnnotation,
    String? G__typename,
  }) {
    return GDeleteMapAnnotationData(
      deleteMapAnnotation: deleteMapAnnotation ?? this.deleteMapAnnotation,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteMapAnnotationData &&
            deleteMapAnnotation == other.deleteMapAnnotation &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, deleteMapAnnotation, G__typename);
  }

  @override
  String toString() {
    return 'GDeleteMapAnnotationData(deleteMapAnnotation: $deleteMapAnnotation, G__typename: $G__typename)';
  }
}
