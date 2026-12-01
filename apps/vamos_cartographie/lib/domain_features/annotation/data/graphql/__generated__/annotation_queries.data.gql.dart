// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/domain_features/annotation/data/graphql/__generated__/annotation_fields.data.gql.dart'
    as _i1;

class GMapAnnotationsData {
  const GMapAnnotationsData({
    required this.mapAnnotations,
    this.G__typename = 'Query',
  });

  factory GMapAnnotationsData.fromJson(Map<String, dynamic> json) {
    return GMapAnnotationsData(
      mapAnnotations: (json['mapAnnotations'] as List<dynamic>)
          .map((_$e) => _i1.GAnnotationDetailsData.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<_i1.GAnnotationDetailsData> mapAnnotations;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['mapAnnotations'] =
        this.mapAnnotations.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GMapAnnotationsData copyWith({
    List<_i1.GAnnotationDetailsData>? mapAnnotations,
    String? G__typename,
  }) {
    return GMapAnnotationsData(
      mapAnnotations: mapAnnotations ?? this.mapAnnotations,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GMapAnnotationsData &&
            _gqlUtils.listEquals(mapAnnotations, other.mapAnnotations) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(mapAnnotations), G__typename);
  }

  @override
  String toString() {
    return 'GMapAnnotationsData(mapAnnotations: $mapAnnotations, G__typename: $G__typename)';
  }
}
