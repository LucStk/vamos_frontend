// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GEditRouteVars {
  const GEditRouteVars({
    required this.tripId,
    required this.input,
  });

  factory GEditRouteVars.fromJson(Map<String, dynamic> json) {
    return GEditRouteVars(
      tripId: (json['tripId'] as String),
      input:
          _i1.GEditRouteInput.fromJson((json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GEditRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GEditRouteVars copyWith({
    String? tripId,
    _i1.GEditRouteInput? input,
  }) {
    return GEditRouteVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GEditRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GEditRouteVars(tripId: $tripId, input: $input)';
  }
}

class GPreviewRouteEditVars {
  const GPreviewRouteEditVars({
    required this.tripId,
    required this.input,
  });

  factory GPreviewRouteEditVars.fromJson(Map<String, dynamic> json) {
    return GPreviewRouteEditVars(
      tripId: (json['tripId'] as String),
      input:
          _i1.GEditRouteInput.fromJson((json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GEditRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GPreviewRouteEditVars copyWith({
    String? tripId,
    _i1.GEditRouteInput? input,
  }) {
    return GPreviewRouteEditVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPreviewRouteEditVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GPreviewRouteEditVars(tripId: $tripId, input: $input)';
  }
}

class GCommitRouteEditVars {
  const GCommitRouteEditVars({
    required this.tripId,
    required this.proposalId,
  });

  factory GCommitRouteEditVars.fromJson(Map<String, dynamic> json) {
    return GCommitRouteEditVars(
      tripId: (json['tripId'] as String),
      proposalId: (json['proposalId'] as String),
    );
  }

  final String tripId;

  final String proposalId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$proposalIdValue = this.proposalId;
    _$result['proposalId'] = _$proposalIdValue;
    return _$result;
  }

  GCommitRouteEditVars copyWith({
    String? tripId,
    String? proposalId,
  }) {
    return GCommitRouteEditVars(
      tripId: tripId ?? this.tripId,
      proposalId: proposalId ?? this.proposalId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCommitRouteEditVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GCommitRouteEditVars(tripId: $tripId, proposalId: $proposalId)';
  }
}

class GDiscardRouteProposalVars {
  const GDiscardRouteProposalVars({required this.tripId});

  factory GDiscardRouteProposalVars.fromJson(Map<String, dynamic> json) {
    return GDiscardRouteProposalVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GDiscardRouteProposalVars copyWith({String? tripId}) {
    return GDiscardRouteProposalVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDiscardRouteProposalVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDiscardRouteProposalVars(tripId: $tripId)';
  }
}

class GSetTripOriginVars {
  const GSetTripOriginVars({
    required this.tripId,
    required this.origin,
  });

  factory GSetTripOriginVars.fromJson(Map<String, dynamic> json) {
    return GSetTripOriginVars(
      tripId: (json['tripId'] as String),
      origin:
          _i1.GLatLngInput.fromJson((json['origin'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GLatLngInput origin;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$originValue = this.origin;
    _$result['origin'] = _$originValue.toJson();
    return _$result;
  }

  GSetTripOriginVars copyWith({
    String? tripId,
    _i1.GLatLngInput? origin,
  }) {
    return GSetTripOriginVars(
      tripId: tripId ?? this.tripId,
      origin: origin ?? this.origin,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetTripOriginVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSetTripOriginVars(tripId: $tripId, origin: $origin)';
  }
}

class GRecordGpsTraceVars {
  const GRecordGpsTraceVars({
    required this.tripId,
    required this.points,
    required this.mobilityType,
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.basedOn = const Value.absent(),
  });

  factory GRecordGpsTraceVars.fromJson(Map<String, dynamic> json) {
    return GRecordGpsTraceVars(
      tripId: (json['tripId'] as String),
      points: (json['points'] as List<dynamic>)
          .map(
              (_$e) => _i1.GLatLngInput.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      mobilityType:
          _i1.GMobilityType.fromJson((json['mobilityType'] as String)),
      start: json.containsKey('start')
          ? Value.present(json['start'] == null
              ? null
              : _i1.GRouteAnchorInput.fromJson(
                  (json['start'] as Map<String, dynamic>)))
          : Value.absent(),
      end: json.containsKey('end')
          ? Value.present(json['end'] == null
              ? null
              : _i1.GRouteAnchorInput.fromJson(
                  (json['end'] as Map<String, dynamic>)))
          : Value.absent(),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
    );
  }

  final String tripId;

  final List<_i1.GLatLngInput> points;

  final _i1.GMobilityType mobilityType;

  final Value<_i1.GRouteAnchorInput> start;

  final Value<_i1.GRouteAnchorInput> end;

  final Value<String> basedOn;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$pointsValue = this.points;
    _$result['points'] = _$pointsValue.map((_$e) => _$e.toJson()).toList();
    final _$mobilityTypeValue = this.mobilityType;
    _$result['mobilityType'] = _$mobilityTypeValue.toJson();
    final _$startValue = this.start;
    if (_$startValue.isPresent) {
      final _$startRequired = _$startValue.requireValue;
      _$result['start'] =
          _$startRequired == null ? null : _$startRequired.toJson();
    }
    final _$endValue = this.end;
    if (_$endValue.isPresent) {
      final _$endRequired = _$endValue.requireValue;
      _$result['end'] = _$endRequired == null ? null : _$endRequired.toJson();
    }
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    return _$result;
  }

  GRecordGpsTraceVars copyWith({
    String? tripId,
    List<_i1.GLatLngInput>? points,
    _i1.GMobilityType? mobilityType,
    Value<_i1.GRouteAnchorInput>? start,
    Value<_i1.GRouteAnchorInput>? end,
    Value<String>? basedOn,
  }) {
    return GRecordGpsTraceVars(
      tripId: tripId ?? this.tripId,
      points: points ?? this.points,
      mobilityType: mobilityType ?? this.mobilityType,
      start: start ?? this.start,
      end: end ?? this.end,
      basedOn: basedOn ?? this.basedOn,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRecordGpsTraceVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRecordGpsTraceVars(tripId: $tripId, points: $points, mobilityType: $mobilityType, start: $start, end: $end, basedOn: $basedOn)';
  }
}

class GDeleteRouteVars {
  const GDeleteRouteVars({required this.tripId});

  factory GDeleteRouteVars.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteVars(tripId: (json['tripId'] as String));
  }

  final String tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    return _$result;
  }

  GDeleteRouteVars copyWith({String? tripId}) {
    return GDeleteRouteVars(tripId: tripId ?? this.tripId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDeleteRouteVars(tripId: $tripId)';
  }
}

class GTrimRouteVars {
  const GTrimRouteVars({
    required this.tripId,
    required this.input,
  });

  factory GTrimRouteVars.fromJson(Map<String, dynamic> json) {
    return GTrimRouteVars(
      tripId: (json['tripId'] as String),
      input:
          _i1.GTrimRouteInput.fromJson((json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GTrimRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GTrimRouteVars copyWith({
    String? tripId,
    _i1.GTrimRouteInput? input,
  }) {
    return GTrimRouteVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTrimRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTrimRouteVars(tripId: $tripId, input: $input)';
  }
}

class GPromoteSketchVars {
  const GPromoteSketchVars({
    required this.tripId,
    required this.input,
  });

  factory GPromoteSketchVars.fromJson(Map<String, dynamic> json) {
    return GPromoteSketchVars(
      tripId: (json['tripId'] as String),
      input: _i1.GPromoteSketchInput.fromJson(
          (json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GPromoteSketchInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GPromoteSketchVars copyWith({
    String? tripId,
    _i1.GPromoteSketchInput? input,
  }) {
    return GPromoteSketchVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPromoteSketchVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GPromoteSketchVars(tripId: $tripId, input: $input)';
  }
}

class GDemoteRouteVars {
  const GDemoteRouteVars({
    required this.tripId,
    required this.input,
  });

  factory GDemoteRouteVars.fromJson(Map<String, dynamic> json) {
    return GDemoteRouteVars(
      tripId: (json['tripId'] as String),
      input: _i1.GDemoteRouteInput.fromJson(
          (json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GDemoteRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GDemoteRouteVars copyWith({
    String? tripId,
    _i1.GDemoteRouteInput? input,
  }) {
    return GDemoteRouteVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDemoteRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDemoteRouteVars(tripId: $tripId, input: $input)';
  }
}

class GAdvanceRouteVars {
  const GAdvanceRouteVars({
    required this.tripId,
    required this.input,
  });

  factory GAdvanceRouteVars.fromJson(Map<String, dynamic> json) {
    return GAdvanceRouteVars(
      tripId: (json['tripId'] as String),
      input:
          _i1.GMoveRouteInput.fromJson((json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GMoveRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GAdvanceRouteVars copyWith({
    String? tripId,
    _i1.GMoveRouteInput? input,
  }) {
    return GAdvanceRouteVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAdvanceRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAdvanceRouteVars(tripId: $tripId, input: $input)';
  }
}

class GRetreatRouteVars {
  const GRetreatRouteVars({
    required this.tripId,
    required this.input,
  });

  factory GRetreatRouteVars.fromJson(Map<String, dynamic> json) {
    return GRetreatRouteVars(
      tripId: (json['tripId'] as String),
      input:
          _i1.GMoveRouteInput.fromJson((json['input'] as Map<String, dynamic>)),
    );
  }

  final String tripId;

  final _i1.GMoveRouteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GRetreatRouteVars copyWith({
    String? tripId,
    _i1.GMoveRouteInput? input,
  }) {
    return GRetreatRouteVars(
      tripId: tripId ?? this.tripId,
      input: input ?? this.input,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRetreatRouteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRetreatRouteVars(tripId: $tripId, input: $input)';
  }
}
