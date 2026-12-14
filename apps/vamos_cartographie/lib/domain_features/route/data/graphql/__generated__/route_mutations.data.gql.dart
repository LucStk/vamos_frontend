// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/domain_features/route/data/graphql/__generated__/route_fields.data.gql.dart'
    as _i1;

class GSetTripOriginData {
  const GSetTripOriginData({
    required this.setTripOrigin,
    this.G__typename = 'Mutation',
  });

  factory GSetTripOriginData.fromJson(Map<String, dynamic> json) {
    return GSetTripOriginData(
      setTripOrigin: _i1.GEditRouteResultData.fromJson(
          (json['setTripOrigin'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData setTripOrigin;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['setTripOrigin'] = this.setTripOrigin.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSetTripOriginData copyWith({
    _i1.GEditRouteResultData? setTripOrigin,
    String? G__typename,
  }) {
    return GSetTripOriginData(
      setTripOrigin: setTripOrigin ?? this.setTripOrigin,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetTripOriginData &&
            setTripOrigin == other.setTripOrigin &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, setTripOrigin, G__typename);
  }

  @override
  String toString() {
    return 'GSetTripOriginData(setTripOrigin: $setTripOrigin, G__typename: $G__typename)';
  }
}

class GDeleteRouteData {
  const GDeleteRouteData({
    required this.deleteRoute,
    this.G__typename = 'Mutation',
  });

  factory GDeleteRouteData.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteData(
      deleteRoute: _i1.GEditRouteResultData.fromJson(
          (json['deleteRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData deleteRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['deleteRoute'] = this.deleteRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDeleteRouteData copyWith({
    _i1.GEditRouteResultData? deleteRoute,
    String? G__typename,
  }) {
    return GDeleteRouteData(
      deleteRoute: deleteRoute ?? this.deleteRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteData &&
            deleteRoute == other.deleteRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, deleteRoute, G__typename);
  }

  @override
  String toString() {
    return 'GDeleteRouteData(deleteRoute: $deleteRoute, G__typename: $G__typename)';
  }
}

class GAdvanceRouteData {
  const GAdvanceRouteData({
    required this.advanceRoute,
    this.G__typename = 'Mutation',
  });

  factory GAdvanceRouteData.fromJson(Map<String, dynamic> json) {
    return GAdvanceRouteData(
      advanceRoute: _i1.GEditRouteResultData.fromJson(
          (json['advanceRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData advanceRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['advanceRoute'] = this.advanceRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAdvanceRouteData copyWith({
    _i1.GEditRouteResultData? advanceRoute,
    String? G__typename,
  }) {
    return GAdvanceRouteData(
      advanceRoute: advanceRoute ?? this.advanceRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAdvanceRouteData &&
            advanceRoute == other.advanceRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, advanceRoute, G__typename);
  }

  @override
  String toString() {
    return 'GAdvanceRouteData(advanceRoute: $advanceRoute, G__typename: $G__typename)';
  }
}

class GRetreatRouteData {
  const GRetreatRouteData({
    required this.retreatRoute,
    this.G__typename = 'Mutation',
  });

  factory GRetreatRouteData.fromJson(Map<String, dynamic> json) {
    return GRetreatRouteData(
      retreatRoute: _i1.GEditRouteResultData.fromJson(
          (json['retreatRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData retreatRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['retreatRoute'] = this.retreatRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRetreatRouteData copyWith({
    _i1.GEditRouteResultData? retreatRoute,
    String? G__typename,
  }) {
    return GRetreatRouteData(
      retreatRoute: retreatRoute ?? this.retreatRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRetreatRouteData &&
            retreatRoute == other.retreatRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, retreatRoute, G__typename);
  }

  @override
  String toString() {
    return 'GRetreatRouteData(retreatRoute: $retreatRoute, G__typename: $G__typename)';
  }
}
