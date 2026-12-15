// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GTripFeedVars {
  const GTripFeedVars({
    required this.tab,
    required this.offset,
    required this.limit,
  });

  factory GTripFeedVars.fromJson(Map<String, dynamic> json) {
    return GTripFeedVars(
      tab: _i1.GTripFeedTab.fromJson((json['tab'] as String)),
      offset: (json['offset'] as int),
      limit: (json['limit'] as int),
    );
  }

  final _i1.GTripFeedTab tab;

  final int offset;

  final int limit;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tabValue = this.tab;
    _$result['tab'] = _$tabValue.toJson();
    final _$offsetValue = this.offset;
    _$result['offset'] = _$offsetValue;
    final _$limitValue = this.limit;
    _$result['limit'] = _$limitValue;
    return _$result;
  }

  GTripFeedVars copyWith({
    _i1.GTripFeedTab? tab,
    int? offset,
    int? limit,
  }) {
    return GTripFeedVars(
      tab: tab ?? this.tab,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripFeedVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTripFeedVars(tab: $tab, offset: $offset, limit: $limit)';
  }
}
