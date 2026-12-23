// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GRouteTraceData {
  const GRouteTraceData({
    required this.routeTrace,
    this.G__typename = 'Query',
  });

  factory GRouteTraceData.fromJson(Map<String, dynamic> json) {
    return GRouteTraceData(
      routeTrace: List<String>.from((json['routeTrace'] as List<dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<String> routeTrace;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeTrace'] = this.routeTrace.map((_$e) => _$e).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteTraceData copyWith({
    List<String>? routeTrace,
    String? G__typename,
  }) {
    return GRouteTraceData(
      routeTrace: routeTrace ?? this.routeTrace,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteTraceData &&
            _gqlUtils.listEquals(routeTrace, other.routeTrace) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(routeTrace), G__typename);
  }

  @override
  String toString() {
    return 'GRouteTraceData(routeTrace: $routeTrace, G__typename: $G__typename)';
  }
}
