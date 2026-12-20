// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GAddContentNoteVars {
  const GAddContentNoteVars({required this.input});

  factory GAddContentNoteVars.fromJson(Map<String, dynamic> json) {
    return GAddContentNoteVars(
        input: _i1.GAddContentNoteInput.fromJson(
            (json['input'] as Map<String, dynamic>)));
  }

  final _i1.GAddContentNoteInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GAddContentNoteVars copyWith({_i1.GAddContentNoteInput? input}) {
    return GAddContentNoteVars(input: input ?? this.input);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentNoteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAddContentNoteVars(input: $input)';
  }
}

class GAddContentImageVars {
  const GAddContentImageVars({required this.input});

  factory GAddContentImageVars.fromJson(Map<String, dynamic> json) {
    return GAddContentImageVars(
        input: _i1.GAddContentImageInput.fromJson(
            (json['input'] as Map<String, dynamic>)));
  }

  final _i1.GAddContentImageInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GAddContentImageVars copyWith({_i1.GAddContentImageInput? input}) {
    return GAddContentImageVars(input: input ?? this.input);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentImageVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAddContentImageVars(input: $input)';
  }
}

class GSetContentNoteVars {
  const GSetContentNoteVars({
    required this.blockId,
    required this.title,
    required this.text,
  });

  factory GSetContentNoteVars.fromJson(Map<String, dynamic> json) {
    return GSetContentNoteVars(
      blockId: (json['blockId'] as String),
      title: (json['title'] as String),
      text: (json['text'] as String),
    );
  }

  final String blockId;

  final String title;

  final String text;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$blockIdValue = this.blockId;
    _$result['blockId'] = _$blockIdValue;
    final _$titleValue = this.title;
    _$result['title'] = _$titleValue;
    final _$textValue = this.text;
    _$result['text'] = _$textValue;
    return _$result;
  }

  GSetContentNoteVars copyWith({
    String? blockId,
    String? title,
    String? text,
  }) {
    return GSetContentNoteVars(
      blockId: blockId ?? this.blockId,
      title: title ?? this.title,
      text: text ?? this.text,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetContentNoteVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSetContentNoteVars(blockId: $blockId, title: $title, text: $text)';
  }
}

class GSetContentCaptionVars {
  const GSetContentCaptionVars({
    required this.blockId,
    required this.caption,
  });

  factory GSetContentCaptionVars.fromJson(Map<String, dynamic> json) {
    return GSetContentCaptionVars(
      blockId: (json['blockId'] as String),
      caption: (json['caption'] as String),
    );
  }

  final String blockId;

  final String caption;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$blockIdValue = this.blockId;
    _$result['blockId'] = _$blockIdValue;
    final _$captionValue = this.caption;
    _$result['caption'] = _$captionValue;
    return _$result;
  }

  GSetContentCaptionVars copyWith({
    String? blockId,
    String? caption,
  }) {
    return GSetContentCaptionVars(
      blockId: blockId ?? this.blockId,
      caption: caption ?? this.caption,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSetContentCaptionVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSetContentCaptionVars(blockId: $blockId, caption: $caption)';
  }
}

class GReorderContentVars {
  const GReorderContentVars({required this.input});

  factory GReorderContentVars.fromJson(Map<String, dynamic> json) {
    return GReorderContentVars(
        input: _i1.GReorderContentInput.fromJson(
            (json['input'] as Map<String, dynamic>)));
  }

  final _i1.GReorderContentInput input;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$inputValue = this.input;
    _$result['input'] = _$inputValue.toJson();
    return _$result;
  }

  GReorderContentVars copyWith({_i1.GReorderContentInput? input}) {
    return GReorderContentVars(input: input ?? this.input);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GReorderContentVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GReorderContentVars(input: $input)';
  }
}

class GRemoveContentBlockVars {
  const GRemoveContentBlockVars({required this.blockId});

  factory GRemoveContentBlockVars.fromJson(Map<String, dynamic> json) {
    return GRemoveContentBlockVars(blockId: (json['blockId'] as String));
  }

  final String blockId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$blockIdValue = this.blockId;
    _$result['blockId'] = _$blockIdValue;
    return _$result;
  }

  GRemoveContentBlockVars copyWith({String? blockId}) {
    return GRemoveContentBlockVars(blockId: blockId ?? this.blockId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRemoveContentBlockVars &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRemoveContentBlockVars(blockId: $blockId)';
  }
}
