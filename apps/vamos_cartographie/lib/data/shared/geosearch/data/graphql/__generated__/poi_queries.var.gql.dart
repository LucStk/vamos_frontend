// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GPointsOfInterestVars {
  const GPointsOfInterestVars({
    required this.bounds,
    required this.categories,
    required this.limit,
  });

  factory GPointsOfInterestVars.fromJson(Map<String, dynamic> json) {
    return GPointsOfInterestVars(
      bounds:
          _i1.GBoundsInput.fromJson((json['bounds'] as Map<String, dynamic>)),
      categories: List<String>.from((json['categories'] as List<dynamic>)),
      limit: (json['limit'] as int),
    );
  }

  final _i1.GBoundsInput bounds;

  final List<String> categories;

  final int limit;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$boundsValue = this.bounds;
    _$result['bounds'] = _$boundsValue.toJson();
    final _$categoriesValue = this.categories;
    _$result['categories'] = _$categoriesValue.map((_$e) => _$e).toList();
    final _$limitValue = this.limit;
    _$result['limit'] = _$limitValue;
    return _$result;
  }

  GPointsOfInterestVars copyWith({
    _i1.GBoundsInput? bounds,
    List<String>? categories,
    int? limit,
  }) {
    return GPointsOfInterestVars(
      bounds: bounds ?? this.bounds,
      categories: categories ?? this.categories,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPointsOfInterestVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GPointsOfInterestVars(bounds: $bounds, categories: $categories, limit: $limit)';
  }
}
