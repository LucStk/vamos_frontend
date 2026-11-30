// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/domain_features/content/data/graphql/__generated__/content_blocks.data.gql.dart'
    as _i1;

class GAddContentNoteData {
  const GAddContentNoteData({
    required this.addContentNote,
    this.G__typename = 'Mutation',
  });

  factory GAddContentNoteData.fromJson(Map<String, dynamic> json) {
    return GAddContentNoteData(
      addContentNote: _i1.GContentBlockDetailsData.fromJson(
          (json['addContentNote'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GContentBlockDetailsData addContentNote;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['addContentNote'] = this.addContentNote.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAddContentNoteData copyWith({
    _i1.GContentBlockDetailsData? addContentNote,
    String? G__typename,
  }) {
    return GAddContentNoteData(
      addContentNote: addContentNote ?? this.addContentNote,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentNoteData &&
            addContentNote == other.addContentNote &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, addContentNote, G__typename);
  }

  @override
  String toString() {
    return 'GAddContentNoteData(addContentNote: $addContentNote, G__typename: $G__typename)';
  }
}

class GAddContentImageData {
  const GAddContentImageData({
    required this.addContentImage,
    this.G__typename = 'Mutation',
  });

  factory GAddContentImageData.fromJson(Map<String, dynamic> json) {
    return GAddContentImageData(
      addContentImage: _i1.GContentBlockDetailsData.fromJson(
          (json['addContentImage'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GContentBlockDetailsData addContentImage;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['addContentImage'] = this.addContentImage.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAddContentImageData copyWith({
    _i1.GContentBlockDetailsData? addContentImage,
    String? G__typename,
  }) {
    return GAddContentImageData(
      addContentImage: addContentImage ?? this.addContentImage,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentImageData &&
            addContentImage == other.addContentImage &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, addContentImage, G__typename);
  }

  @override
  String toString() {
    return 'GAddContentImageData(addContentImage: $addContentImage, G__typename: $G__typename)';
  }
}

class GSetContentNoteData {
  const GSetContentNoteData({
    required this.setContentNote,
    this.G__typename = 'Mutation',
  });

  factory GSetContentNoteData.fromJson(Map<String, dynamic> json) {
    return GSetContentNoteData(
      setContentNote: _i1.GContentBlockDetailsData.fromJson(
          (json['setContentNote'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GContentBlockDetailsData setContentNote;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['setContentNote'] = this.setContentNote.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSetContentNoteData copyWith({
    _i1.GContentBlockDetailsData? setContentNote,
    String? G__typename,
  }) {
    return GSetContentNoteData(
      setContentNote: setContentNote ?? this.setContentNote,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetContentNoteData &&
            setContentNote == other.setContentNote &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, setContentNote, G__typename);
  }

  @override
  String toString() {
    return 'GSetContentNoteData(setContentNote: $setContentNote, G__typename: $G__typename)';
  }
}

class GSetContentCaptionData {
  const GSetContentCaptionData({
    required this.setContentCaption,
    this.G__typename = 'Mutation',
  });

  factory GSetContentCaptionData.fromJson(Map<String, dynamic> json) {
    return GSetContentCaptionData(
      setContentCaption: _i1.GContentBlockDetailsData.fromJson(
          (json['setContentCaption'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GContentBlockDetailsData setContentCaption;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['setContentCaption'] = this.setContentCaption.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSetContentCaptionData copyWith({
    _i1.GContentBlockDetailsData? setContentCaption,
    String? G__typename,
  }) {
    return GSetContentCaptionData(
      setContentCaption: setContentCaption ?? this.setContentCaption,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetContentCaptionData &&
            setContentCaption == other.setContentCaption &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, setContentCaption, G__typename);
  }

  @override
  String toString() {
    return 'GSetContentCaptionData(setContentCaption: $setContentCaption, G__typename: $G__typename)';
  }
}

class GReorderContentData {
  const GReorderContentData({
    required this.reorderContent,
    this.G__typename = 'Mutation',
  });

  factory GReorderContentData.fromJson(Map<String, dynamic> json) {
    return GReorderContentData(
      reorderContent: (json['reorderContent'] as List<dynamic>)
          .map((_$e) => _i1.GContentBlockDetailsData.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<_i1.GContentBlockDetailsData> reorderContent;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['reorderContent'] =
        this.reorderContent.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GReorderContentData copyWith({
    List<_i1.GContentBlockDetailsData>? reorderContent,
    String? G__typename,
  }) {
    return GReorderContentData(
      reorderContent: reorderContent ?? this.reorderContent,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GReorderContentData &&
            _gqlUtils.listEquals(reorderContent, other.reorderContent) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(reorderContent), G__typename);
  }

  @override
  String toString() {
    return 'GReorderContentData(reorderContent: $reorderContent, G__typename: $G__typename)';
  }
}

class GRemoveContentBlockData {
  const GRemoveContentBlockData({
    required this.removeContentBlock,
    this.G__typename = 'Mutation',
  });

  factory GRemoveContentBlockData.fromJson(Map<String, dynamic> json) {
    return GRemoveContentBlockData(
      removeContentBlock: (json['removeContentBlock'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool removeContentBlock;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['removeContentBlock'] = this.removeContentBlock;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRemoveContentBlockData copyWith({
    bool? removeContentBlock,
    String? G__typename,
  }) {
    return GRemoveContentBlockData(
      removeContentBlock: removeContentBlock ?? this.removeContentBlock,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRemoveContentBlockData &&
            removeContentBlock == other.removeContentBlock &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, removeContentBlock, G__typename);
  }

  @override
  String toString() {
    return 'GRemoveContentBlockData(removeContentBlock: $removeContentBlock, G__typename: $G__typename)';
  }
}
