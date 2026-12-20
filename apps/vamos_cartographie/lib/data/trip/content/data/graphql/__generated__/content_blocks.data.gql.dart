// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GContentBlockDetails {
  String get id;
  int get order;
  _i1.GContentBlockKind get kind;
  String get caption;
  String get title;
  String get text;
  GContentBlockDetails_file? get file;
  String get G__typename;
}

abstract class GContentBlockDetails_file {
  String get id;
  String get filename;
  String get url;
  String get G__typename;
}

class GContentBlockDetailsData implements GContentBlockDetails {
  const GContentBlockDetailsData({
    required this.id,
    required this.order,
    required this.kind,
    required this.caption,
    required this.title,
    required this.text,
    this.file,
    this.G__typename = 'ContentBlockType',
  });

  factory GContentBlockDetailsData.fromJson(Map<String, dynamic> json) {
    return GContentBlockDetailsData(
      id: (json['id'] as String),
      order: (json['order'] as int),
      kind: _i1.GContentBlockKind.fromJson((json['kind'] as String)),
      caption: (json['caption'] as String),
      title: (json['title'] as String),
      text: (json['text'] as String),
      file: json['file'] == null
          ? null
          : GContentBlockDetailsData_file.fromJson(
              (json['file'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final int order;

  final _i1.GContentBlockKind kind;

  final String caption;

  final String title;

  final String text;

  final GContentBlockDetailsData_file? file;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['order'] = this.order;
    _$result['kind'] = this.kind.toJson();
    _$result['caption'] = this.caption;
    _$result['title'] = this.title;
    _$result['text'] = this.text;
    final _$fileValue = this.file;
    _$result['file'] = _$fileValue == null ? null : _$fileValue.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GContentBlockDetailsData copyWith({
    String? id,
    int? order,
    _i1.GContentBlockKind? kind,
    String? caption,
    String? title,
    String? text,
    GContentBlockDetailsData_file? file,
    bool fileIsSet = false,
    String? G__typename,
  }) {
    return GContentBlockDetailsData(
      id: id ?? this.id,
      order: order ?? this.order,
      kind: kind ?? this.kind,
      caption: caption ?? this.caption,
      title: title ?? this.title,
      text: text ?? this.text,
      file: file != null || fileIsSet ? file : this.file,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GContentBlockDetailsData &&
            id == other.id &&
            order == other.order &&
            kind == other.kind &&
            caption == other.caption &&
            title == other.title &&
            text == other.text &&
            file == other.file &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, order, kind, caption, title, text, file, G__typename);
  }

  @override
  String toString() {
    return 'GContentBlockDetailsData(id: $id, order: $order, kind: $kind, caption: $caption, title: $title, text: $text, file: $file, G__typename: $G__typename)';
  }
}

class GContentBlockDetailsData_file implements GContentBlockDetails_file {
  const GContentBlockDetailsData_file({
    required this.id,
    required this.filename,
    required this.url,
    this.G__typename = 'StoredFileType',
  });

  factory GContentBlockDetailsData_file.fromJson(Map<String, dynamic> json) {
    return GContentBlockDetailsData_file(
      id: (json['id'] as String),
      filename: (json['filename'] as String),
      url: (json['url'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String filename;

  final String url;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['filename'] = this.filename;
    _$result['url'] = this.url;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GContentBlockDetailsData_file copyWith({
    String? id,
    String? filename,
    String? url,
    String? G__typename,
  }) {
    return GContentBlockDetailsData_file(
      id: id ?? this.id,
      filename: filename ?? this.filename,
      url: url ?? this.url,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GContentBlockDetailsData_file &&
            id == other.id &&
            filename == other.filename &&
            url == other.url &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, filename, url, G__typename);
  }

  @override
  String toString() {
    return 'GContentBlockDetailsData_file(id: $id, filename: $filename, url: $url, G__typename: $G__typename)';
  }
}

class GContentBlocksData {
  const GContentBlocksData({
    required this.contentBlocks,
    this.G__typename = 'Query',
  });

  factory GContentBlocksData.fromJson(Map<String, dynamic> json) {
    return GContentBlocksData(
      contentBlocks: (json['contentBlocks'] as List<dynamic>)
          .map((_$e) =>
              GContentBlockDetailsData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GContentBlockDetailsData> contentBlocks;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['contentBlocks'] =
        this.contentBlocks.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GContentBlocksData copyWith({
    List<GContentBlockDetailsData>? contentBlocks,
    String? G__typename,
  }) {
    return GContentBlocksData(
      contentBlocks: contentBlocks ?? this.contentBlocks,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GContentBlocksData &&
            _gqlUtils.listEquals(contentBlocks, other.contentBlocks) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(contentBlocks), G__typename);
  }

  @override
  String toString() {
    return 'GContentBlocksData(contentBlocks: $contentBlocks, G__typename: $G__typename)';
  }
}
