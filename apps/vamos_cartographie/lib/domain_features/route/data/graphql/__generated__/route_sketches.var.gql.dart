// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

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

class GArrangeRouteSketchesVars {
  const GArrangeRouteSketchesVars({
    required this.tripId,
    required this.order,
    required this.hidden,
  });

  factory GArrangeRouteSketchesVars.fromJson(Map<String, dynamic> json) {
    return GArrangeRouteSketchesVars(
      tripId: (json['tripId'] as String),
      order: List<String>.from((json['order'] as List<dynamic>)),
      hidden: List<String>.from((json['hidden'] as List<dynamic>)),
    );
  }

  final String tripId;

  final List<String> order;

  final List<String> hidden;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$orderValue = this.order;
    _$result['order'] = _$orderValue.map((_$e) => _$e).toList();
    final _$hiddenValue = this.hidden;
    _$result['hidden'] = _$hiddenValue.map((_$e) => _$e).toList();
    return _$result;
  }

  GArrangeRouteSketchesVars copyWith({
    String? tripId,
    List<String>? order,
    List<String>? hidden,
  }) {
    return GArrangeRouteSketchesVars(
      tripId: tripId ?? this.tripId,
      order: order ?? this.order,
      hidden: hidden ?? this.hidden,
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
    return 'GArrangeRouteSketchesVars(tripId: $tripId, order: $order, hidden: $hidden)';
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
