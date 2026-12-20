// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GRunNoteDetails {
  String get id;
  String? get stayId;
  String get spanId;
  String get title;
  String get G__typename;
}

class GRunNoteDetailsData implements GRunNoteDetails {
  const GRunNoteDetailsData({
    required this.id,
    this.stayId,
    required this.spanId,
    required this.title,
    this.G__typename = 'RunNoteType',
  });

  factory GRunNoteDetailsData.fromJson(Map<String, dynamic> json) {
    return GRunNoteDetailsData(
      id: (json['id'] as String),
      stayId: json['stayId'] == null ? null : (json['stayId'] as String),
      spanId: (json['spanId'] as String),
      title: (json['title'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String? stayId;

  final String spanId;

  final String title;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    final _$stayIdValue = this.stayId;
    _$result['stayId'] = _$stayIdValue == null ? null : _$stayIdValue;
    _$result['spanId'] = this.spanId;
    _$result['title'] = this.title;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRunNoteDetailsData copyWith({
    String? id,
    String? stayId,
    bool stayIdIsSet = false,
    String? spanId,
    String? title,
    String? G__typename,
  }) {
    return GRunNoteDetailsData(
      id: id ?? this.id,
      stayId: stayId != null || stayIdIsSet ? stayId : this.stayId,
      spanId: spanId ?? this.spanId,
      title: title ?? this.title,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRunNoteDetailsData &&
            id == other.id &&
            stayId == other.stayId &&
            spanId == other.spanId &&
            title == other.title &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, stayId, spanId, title, G__typename);
  }

  @override
  String toString() {
    return 'GRunNoteDetailsData(id: $id, stayId: $stayId, spanId: $spanId, title: $title, G__typename: $G__typename)';
  }
}

class GRunNotesData {
  const GRunNotesData({
    required this.runNotes,
    this.G__typename = 'Query',
  });

  factory GRunNotesData.fromJson(Map<String, dynamic> json) {
    return GRunNotesData(
      runNotes: (json['runNotes'] as List<dynamic>)
          .map((_$e) =>
              GRunNoteDetailsData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GRunNoteDetailsData> runNotes;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['runNotes'] = this.runNotes.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRunNotesData copyWith({
    List<GRunNoteDetailsData>? runNotes,
    String? G__typename,
  }) {
    return GRunNotesData(
      runNotes: runNotes ?? this.runNotes,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRunNotesData &&
            _gqlUtils.listEquals(runNotes, other.runNotes) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.listHash(runNotes), G__typename);
  }

  @override
  String toString() {
    return 'GRunNotesData(runNotes: $runNotes, G__typename: $G__typename)';
  }
}

class GSetRunTitleData {
  const GSetRunTitleData({
    this.setRunTitle,
    this.G__typename = 'Mutation',
  });

  factory GSetRunTitleData.fromJson(Map<String, dynamic> json) {
    return GSetRunTitleData(
      setRunTitle: json['setRunTitle'] == null
          ? null
          : GRunNoteDetailsData.fromJson(
              (json['setRunTitle'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GRunNoteDetailsData? setRunTitle;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$setRunTitleValue = this.setRunTitle;
    _$result['setRunTitle'] =
        _$setRunTitleValue == null ? null : _$setRunTitleValue.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSetRunTitleData copyWith({
    GRunNoteDetailsData? setRunTitle,
    bool setRunTitleIsSet = false,
    String? G__typename,
  }) {
    return GSetRunTitleData(
      setRunTitle: setRunTitle != null || setRunTitleIsSet
          ? setRunTitle
          : this.setRunTitle,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetRunTitleData &&
            setRunTitle == other.setRunTitle &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, setRunTitle, G__typename);
  }

  @override
  String toString() {
    return 'GSetRunTitleData(setRunTitle: $setRunTitle, G__typename: $G__typename)';
  }
}
