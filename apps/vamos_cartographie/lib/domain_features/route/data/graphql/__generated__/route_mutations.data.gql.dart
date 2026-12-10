// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/domain_features/route/data/graphql/__generated__/route_fields.data.gql.dart'
    as _i1;

class GEditRouteData {
  const GEditRouteData({
    required this.editRoute,
    this.G__typename = 'Mutation',
  });

  factory GEditRouteData.fromJson(Map<String, dynamic> json) {
    return GEditRouteData(
      editRoute: _i1.GEditRouteResultData.fromJson(
          (json['editRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData editRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['editRoute'] = this.editRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GEditRouteData copyWith({
    _i1.GEditRouteResultData? editRoute,
    String? G__typename,
  }) {
    return GEditRouteData(
      editRoute: editRoute ?? this.editRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GEditRouteData &&
            editRoute == other.editRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, editRoute, G__typename);
  }

  @override
  String toString() {
    return 'GEditRouteData(editRoute: $editRoute, G__typename: $G__typename)';
  }
}

class GPreviewRouteEditData {
  const GPreviewRouteEditData({
    required this.previewRouteEdit,
    this.G__typename = 'Mutation',
  });

  factory GPreviewRouteEditData.fromJson(Map<String, dynamic> json) {
    return GPreviewRouteEditData(
      previewRouteEdit: _i1.GRoutePreviewResultData.fromJson(
          (json['previewRouteEdit'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GRoutePreviewResultData previewRouteEdit;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['previewRouteEdit'] = this.previewRouteEdit.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPreviewRouteEditData copyWith({
    _i1.GRoutePreviewResultData? previewRouteEdit,
    String? G__typename,
  }) {
    return GPreviewRouteEditData(
      previewRouteEdit: previewRouteEdit ?? this.previewRouteEdit,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPreviewRouteEditData &&
            previewRouteEdit == other.previewRouteEdit &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, previewRouteEdit, G__typename);
  }

  @override
  String toString() {
    return 'GPreviewRouteEditData(previewRouteEdit: $previewRouteEdit, G__typename: $G__typename)';
  }
}

class GCommitRouteEditData {
  const GCommitRouteEditData({
    required this.commitRouteEdit,
    this.G__typename = 'Mutation',
  });

  factory GCommitRouteEditData.fromJson(Map<String, dynamic> json) {
    return GCommitRouteEditData(
      commitRouteEdit: _i1.GEditRouteResultData.fromJson(
          (json['commitRouteEdit'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData commitRouteEdit;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['commitRouteEdit'] = this.commitRouteEdit.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GCommitRouteEditData copyWith({
    _i1.GEditRouteResultData? commitRouteEdit,
    String? G__typename,
  }) {
    return GCommitRouteEditData(
      commitRouteEdit: commitRouteEdit ?? this.commitRouteEdit,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCommitRouteEditData &&
            commitRouteEdit == other.commitRouteEdit &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, commitRouteEdit, G__typename);
  }

  @override
  String toString() {
    return 'GCommitRouteEditData(commitRouteEdit: $commitRouteEdit, G__typename: $G__typename)';
  }
}

class GDiscardRouteProposalData {
  const GDiscardRouteProposalData({
    required this.discardRouteProposal,
    this.G__typename = 'Mutation',
  });

  factory GDiscardRouteProposalData.fromJson(Map<String, dynamic> json) {
    return GDiscardRouteProposalData(
      discardRouteProposal: (json['discardRouteProposal'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool discardRouteProposal;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['discardRouteProposal'] = this.discardRouteProposal;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDiscardRouteProposalData copyWith({
    bool? discardRouteProposal,
    String? G__typename,
  }) {
    return GDiscardRouteProposalData(
      discardRouteProposal: discardRouteProposal ?? this.discardRouteProposal,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDiscardRouteProposalData &&
            discardRouteProposal == other.discardRouteProposal &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, discardRouteProposal, G__typename);
  }

  @override
  String toString() {
    return 'GDiscardRouteProposalData(discardRouteProposal: $discardRouteProposal, G__typename: $G__typename)';
  }
}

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

class GRecordGpsTraceData {
  const GRecordGpsTraceData({
    required this.recordGpsTrace,
    this.G__typename = 'Mutation',
  });

  factory GRecordGpsTraceData.fromJson(Map<String, dynamic> json) {
    return GRecordGpsTraceData(
      recordGpsTrace: _i1.GEditRouteResultData.fromJson(
          (json['recordGpsTrace'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData recordGpsTrace;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['recordGpsTrace'] = this.recordGpsTrace.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRecordGpsTraceData copyWith({
    _i1.GEditRouteResultData? recordGpsTrace,
    String? G__typename,
  }) {
    return GRecordGpsTraceData(
      recordGpsTrace: recordGpsTrace ?? this.recordGpsTrace,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRecordGpsTraceData &&
            recordGpsTrace == other.recordGpsTrace &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, recordGpsTrace, G__typename);
  }

  @override
  String toString() {
    return 'GRecordGpsTraceData(recordGpsTrace: $recordGpsTrace, G__typename: $G__typename)';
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

class GTrimRouteData {
  const GTrimRouteData({
    required this.trimRoute,
    this.G__typename = 'Mutation',
  });

  factory GTrimRouteData.fromJson(Map<String, dynamic> json) {
    return GTrimRouteData(
      trimRoute: _i1.GEditRouteResultData.fromJson(
          (json['trimRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData trimRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['trimRoute'] = this.trimRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTrimRouteData copyWith({
    _i1.GEditRouteResultData? trimRoute,
    String? G__typename,
  }) {
    return GTrimRouteData(
      trimRoute: trimRoute ?? this.trimRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTrimRouteData &&
            trimRoute == other.trimRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, trimRoute, G__typename);
  }

  @override
  String toString() {
    return 'GTrimRouteData(trimRoute: $trimRoute, G__typename: $G__typename)';
  }
}

class GPromoteSketchData {
  const GPromoteSketchData({
    required this.promoteSketch,
    this.G__typename = 'Mutation',
  });

  factory GPromoteSketchData.fromJson(Map<String, dynamic> json) {
    return GPromoteSketchData(
      promoteSketch: _i1.GEditRouteResultData.fromJson(
          (json['promoteSketch'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData promoteSketch;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['promoteSketch'] = this.promoteSketch.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GPromoteSketchData copyWith({
    _i1.GEditRouteResultData? promoteSketch,
    String? G__typename,
  }) {
    return GPromoteSketchData(
      promoteSketch: promoteSketch ?? this.promoteSketch,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPromoteSketchData &&
            promoteSketch == other.promoteSketch &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, promoteSketch, G__typename);
  }

  @override
  String toString() {
    return 'GPromoteSketchData(promoteSketch: $promoteSketch, G__typename: $G__typename)';
  }
}

class GDemoteRouteData {
  const GDemoteRouteData({
    required this.demoteRoute,
    this.G__typename = 'Mutation',
  });

  factory GDemoteRouteData.fromJson(Map<String, dynamic> json) {
    return GDemoteRouteData(
      demoteRoute: _i1.GEditRouteResultData.fromJson(
          (json['demoteRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GEditRouteResultData demoteRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['demoteRoute'] = this.demoteRoute.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDemoteRouteData copyWith({
    _i1.GEditRouteResultData? demoteRoute,
    String? G__typename,
  }) {
    return GDemoteRouteData(
      demoteRoute: demoteRoute ?? this.demoteRoute,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDemoteRouteData &&
            demoteRoute == other.demoteRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, demoteRoute, G__typename);
  }

  @override
  String toString() {
    return 'GDemoteRouteData(demoteRoute: $demoteRoute, G__typename: $G__typename)';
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
