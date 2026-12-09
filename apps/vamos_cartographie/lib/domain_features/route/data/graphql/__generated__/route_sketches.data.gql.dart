// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GRouteSketchFields {
  String get id;
  String? get title;
  String get updatedAt;
  Object get nodes;
  Object get edges;
  String get G__typename;
}

class GRouteSketchFieldsData implements GRouteSketchFields {
  const GRouteSketchFieldsData({
    required this.id,
    this.title,
    required this.updatedAt,
    required this.nodes,
    required this.edges,
    this.G__typename = 'RouteSketch',
  });

  factory GRouteSketchFieldsData.fromJson(Map<String, dynamic> json) {
    return GRouteSketchFieldsData(
      id: (json['id'] as String),
      title: json['title'] == null ? null : (json['title'] as String),
      updatedAt: (json['updatedAt'] as String),
      nodes: (json['nodes'] as Object),
      edges: (json['edges'] as Object),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String? title;

  final String updatedAt;

  final Object nodes;

  final Object edges;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    final _$titleValue = this.title;
    _$result['title'] = _$titleValue == null ? null : _$titleValue;
    _$result['updatedAt'] = this.updatedAt;
    _$result['nodes'] = this.nodes;
    _$result['edges'] = this.edges;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteSketchFieldsData copyWith({
    String? id,
    String? title,
    bool titleIsSet = false,
    String? updatedAt,
    Object? nodes,
    Object? edges,
    String? G__typename,
  }) {
    return GRouteSketchFieldsData(
      id: id ?? this.id,
      title: title != null || titleIsSet ? title : this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      nodes: nodes ?? this.nodes,
      edges: edges ?? this.edges,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteSketchFieldsData &&
            id == other.id &&
            title == other.title &&
            updatedAt == other.updatedAt &&
            nodes == other.nodes &&
            edges == other.edges &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, title, updatedAt, nodes, edges, G__typename);
  }

  @override
  String toString() {
    return 'GRouteSketchFieldsData(id: $id, title: $title, updatedAt: $updatedAt, nodes: $nodes, edges: $edges, G__typename: $G__typename)';
  }
}

class GFetchRouteSketchesData {
  const GFetchRouteSketchesData({
    required this.routeSketches,
    this.G__typename = 'Query',
  });

  factory GFetchRouteSketchesData.fromJson(Map<String, dynamic> json) {
    return GFetchRouteSketchesData(
      routeSketches: (json['routeSketches'] as List<dynamic>)
          .map((_$e) =>
              GRouteSketchFieldsData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GRouteSketchFieldsData> routeSketches;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeSketches'] =
        this.routeSketches.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GFetchRouteSketchesData copyWith({
    List<GRouteSketchFieldsData>? routeSketches,
    String? G__typename,
  }) {
    return GFetchRouteSketchesData(
      routeSketches: routeSketches ?? this.routeSketches,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchRouteSketchesData &&
            _gqlUtils.listEquals(routeSketches, other.routeSketches) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(routeSketches), G__typename);
  }

  @override
  String toString() {
    return 'GFetchRouteSketchesData(routeSketches: $routeSketches, G__typename: $G__typename)';
  }
}

class GSaveRouteSketchData {
  const GSaveRouteSketchData({
    required this.saveRouteSketch,
    this.G__typename = 'Mutation',
  });

  factory GSaveRouteSketchData.fromJson(Map<String, dynamic> json) {
    return GSaveRouteSketchData(
      saveRouteSketch: GRouteSketchFieldsData.fromJson(
          (json['saveRouteSketch'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GRouteSketchFieldsData saveRouteSketch;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['saveRouteSketch'] = this.saveRouteSketch.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSaveRouteSketchData copyWith({
    GRouteSketchFieldsData? saveRouteSketch,
    String? G__typename,
  }) {
    return GSaveRouteSketchData(
      saveRouteSketch: saveRouteSketch ?? this.saveRouteSketch,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSaveRouteSketchData &&
            saveRouteSketch == other.saveRouteSketch &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, saveRouteSketch, G__typename);
  }

  @override
  String toString() {
    return 'GSaveRouteSketchData(saveRouteSketch: $saveRouteSketch, G__typename: $G__typename)';
  }
}

class GDeleteRouteSketchData {
  const GDeleteRouteSketchData({
    required this.deleteRouteSketch,
    this.G__typename = 'Mutation',
  });

  factory GDeleteRouteSketchData.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteSketchData(
      deleteRouteSketch: (json['deleteRouteSketch'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool deleteRouteSketch;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['deleteRouteSketch'] = this.deleteRouteSketch;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDeleteRouteSketchData copyWith({
    bool? deleteRouteSketch,
    String? G__typename,
  }) {
    return GDeleteRouteSketchData(
      deleteRouteSketch: deleteRouteSketch ?? this.deleteRouteSketch,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteSketchData &&
            deleteRouteSketch == other.deleteRouteSketch &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, deleteRouteSketch, G__typename);
  }

  @override
  String toString() {
    return 'GDeleteRouteSketchData(deleteRouteSketch: $deleteRouteSketch, G__typename: $G__typename)';
  }
}
