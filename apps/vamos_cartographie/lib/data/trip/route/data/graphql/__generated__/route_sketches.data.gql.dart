// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GRouteSketchFields {
  String get id;
  String? get title;
  String get updatedAt;
  Object get nodes;
  Object get edges;
  int? get rank;
  bool get hidden;
  GRouteSketchFields_officialRoute? get officialRoute;
  String get G__typename;
}

abstract class GRouteSketchFields_officialRoute {
  String get id;
  String get name;
  String get category;
  String get G__typename;
}

class GRouteSketchFieldsData implements GRouteSketchFields {
  const GRouteSketchFieldsData({
    required this.id,
    this.title,
    required this.updatedAt,
    required this.nodes,
    required this.edges,
    this.rank,
    required this.hidden,
    this.officialRoute,
    this.G__typename = 'RouteSketch',
  });

  factory GRouteSketchFieldsData.fromJson(Map<String, dynamic> json) {
    return GRouteSketchFieldsData(
      id: (json['id'] as String),
      title: json['title'] == null ? null : (json['title'] as String),
      updatedAt: (json['updatedAt'] as String),
      nodes: (json['nodes'] as Object),
      edges: (json['edges'] as Object),
      rank: json['rank'] == null ? null : (json['rank'] as int),
      hidden: (json['hidden'] as bool),
      officialRoute: json['officialRoute'] == null
          ? null
          : GRouteSketchFieldsData_officialRoute.fromJson(
              (json['officialRoute'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String? title;

  final String updatedAt;

  final Object nodes;

  final Object edges;

  final int? rank;

  final bool hidden;

  final GRouteSketchFieldsData_officialRoute? officialRoute;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    final _$titleValue = this.title;
    _$result['title'] = _$titleValue == null ? null : _$titleValue;
    _$result['updatedAt'] = this.updatedAt;
    _$result['nodes'] = this.nodes;
    _$result['edges'] = this.edges;
    final _$rankValue = this.rank;
    _$result['rank'] = _$rankValue == null ? null : _$rankValue;
    _$result['hidden'] = this.hidden;
    final _$officialRouteValue = this.officialRoute;
    _$result['officialRoute'] =
        _$officialRouteValue == null ? null : _$officialRouteValue.toJson();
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
    int? rank,
    bool rankIsSet = false,
    bool? hidden,
    GRouteSketchFieldsData_officialRoute? officialRoute,
    bool officialRouteIsSet = false,
    String? G__typename,
  }) {
    return GRouteSketchFieldsData(
      id: id ?? this.id,
      title: title != null || titleIsSet ? title : this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      nodes: nodes ?? this.nodes,
      edges: edges ?? this.edges,
      rank: rank != null || rankIsSet ? rank : this.rank,
      hidden: hidden ?? this.hidden,
      officialRoute: officialRoute != null || officialRouteIsSet
          ? officialRoute
          : this.officialRoute,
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
            rank == other.rank &&
            hidden == other.hidden &&
            officialRoute == other.officialRoute &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, updatedAt, nodes, edges, rank,
        hidden, officialRoute, G__typename);
  }

  @override
  String toString() {
    return 'GRouteSketchFieldsData(id: $id, title: $title, updatedAt: $updatedAt, nodes: $nodes, edges: $edges, rank: $rank, hidden: $hidden, officialRoute: $officialRoute, G__typename: $G__typename)';
  }
}

class GRouteSketchFieldsData_officialRoute
    implements GRouteSketchFields_officialRoute {
  const GRouteSketchFieldsData_officialRoute({
    required this.id,
    required this.name,
    required this.category,
    this.G__typename = 'OfficialRoute',
  });

  factory GRouteSketchFieldsData_officialRoute.fromJson(
      Map<String, dynamic> json) {
    return GRouteSketchFieldsData_officialRoute(
      id: (json['id'] as String),
      name: (json['name'] as String),
      category: (json['category'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String name;

  final String category;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['name'] = this.name;
    _$result['category'] = this.category;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteSketchFieldsData_officialRoute copyWith({
    String? id,
    String? name,
    String? category,
    String? G__typename,
  }) {
    return GRouteSketchFieldsData_officialRoute(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteSketchFieldsData_officialRoute &&
            id == other.id &&
            name == other.name &&
            category == other.category &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, category, G__typename);
  }

  @override
  String toString() {
    return 'GRouteSketchFieldsData_officialRoute(id: $id, name: $name, category: $category, G__typename: $G__typename)';
  }
}

abstract class GRouteCompositionFields {
  String get id;
  String? get title;
  String get updatedAt;
  Object get pieces;
  int? get rank;
  bool get hidden;
  bool get followed;
  String get G__typename;
}

class GRouteCompositionFieldsData implements GRouteCompositionFields {
  const GRouteCompositionFieldsData({
    required this.id,
    this.title,
    required this.updatedAt,
    required this.pieces,
    this.rank,
    required this.hidden,
    required this.followed,
    this.G__typename = 'RouteComposition',
  });

  factory GRouteCompositionFieldsData.fromJson(Map<String, dynamic> json) {
    return GRouteCompositionFieldsData(
      id: (json['id'] as String),
      title: json['title'] == null ? null : (json['title'] as String),
      updatedAt: (json['updatedAt'] as String),
      pieces: (json['pieces'] as Object),
      rank: json['rank'] == null ? null : (json['rank'] as int),
      hidden: (json['hidden'] as bool),
      followed: (json['followed'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String? title;

  final String updatedAt;

  final Object pieces;

  final int? rank;

  final bool hidden;

  final bool followed;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    final _$titleValue = this.title;
    _$result['title'] = _$titleValue == null ? null : _$titleValue;
    _$result['updatedAt'] = this.updatedAt;
    _$result['pieces'] = this.pieces;
    final _$rankValue = this.rank;
    _$result['rank'] = _$rankValue == null ? null : _$rankValue;
    _$result['hidden'] = this.hidden;
    _$result['followed'] = this.followed;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteCompositionFieldsData copyWith({
    String? id,
    String? title,
    bool titleIsSet = false,
    String? updatedAt,
    Object? pieces,
    int? rank,
    bool rankIsSet = false,
    bool? hidden,
    bool? followed,
    String? G__typename,
  }) {
    return GRouteCompositionFieldsData(
      id: id ?? this.id,
      title: title != null || titleIsSet ? title : this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      pieces: pieces ?? this.pieces,
      rank: rank != null || rankIsSet ? rank : this.rank,
      hidden: hidden ?? this.hidden,
      followed: followed ?? this.followed,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteCompositionFieldsData &&
            id == other.id &&
            title == other.title &&
            updatedAt == other.updatedAt &&
            pieces == other.pieces &&
            rank == other.rank &&
            hidden == other.hidden &&
            followed == other.followed &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, updatedAt, pieces, rank, hidden,
        followed, G__typename);
  }

  @override
  String toString() {
    return 'GRouteCompositionFieldsData(id: $id, title: $title, updatedAt: $updatedAt, pieces: $pieces, rank: $rank, hidden: $hidden, followed: $followed, G__typename: $G__typename)';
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

class GFetchLayerFoldersData {
  const GFetchLayerFoldersData({
    required this.layerFolders,
    this.G__typename = 'Query',
  });

  factory GFetchLayerFoldersData.fromJson(Map<String, dynamic> json) {
    return GFetchLayerFoldersData(
      layerFolders: (json['layerFolders'] as Object),
      G__typename: (json['__typename'] as String),
    );
  }

  final Object layerFolders;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['layerFolders'] = this.layerFolders;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GFetchLayerFoldersData copyWith({
    Object? layerFolders,
    String? G__typename,
  }) {
    return GFetchLayerFoldersData(
      layerFolders: layerFolders ?? this.layerFolders,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchLayerFoldersData &&
            layerFolders == other.layerFolders &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, layerFolders, G__typename);
  }

  @override
  String toString() {
    return 'GFetchLayerFoldersData(layerFolders: $layerFolders, G__typename: $G__typename)';
  }
}

class GArrangeRouteSketchesData {
  const GArrangeRouteSketchesData({
    required this.arrangeRouteSketches,
    this.G__typename = 'Mutation',
  });

  factory GArrangeRouteSketchesData.fromJson(Map<String, dynamic> json) {
    return GArrangeRouteSketchesData(
      arrangeRouteSketches: (json['arrangeRouteSketches'] as List<dynamic>)
          .map((_$e) => GArrangeRouteSketchesData_arrangeRouteSketches.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GArrangeRouteSketchesData_arrangeRouteSketches>
      arrangeRouteSketches;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['arrangeRouteSketches'] =
        this.arrangeRouteSketches.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GArrangeRouteSketchesData copyWith({
    List<GArrangeRouteSketchesData_arrangeRouteSketches>? arrangeRouteSketches,
    String? G__typename,
  }) {
    return GArrangeRouteSketchesData(
      arrangeRouteSketches: arrangeRouteSketches ?? this.arrangeRouteSketches,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GArrangeRouteSketchesData &&
            _gqlUtils.listEquals(
                arrangeRouteSketches, other.arrangeRouteSketches) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(arrangeRouteSketches), G__typename);
  }

  @override
  String toString() {
    return 'GArrangeRouteSketchesData(arrangeRouteSketches: $arrangeRouteSketches, G__typename: $G__typename)';
  }
}

class GArrangeRouteSketchesData_arrangeRouteSketches {
  const GArrangeRouteSketchesData_arrangeRouteSketches({
    required this.id,
    this.G__typename = 'RouteSketch',
  });

  factory GArrangeRouteSketchesData_arrangeRouteSketches.fromJson(
      Map<String, dynamic> json) {
    return GArrangeRouteSketchesData_arrangeRouteSketches(
      id: (json['id'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GArrangeRouteSketchesData_arrangeRouteSketches copyWith({
    String? id,
    String? G__typename,
  }) {
    return GArrangeRouteSketchesData_arrangeRouteSketches(
      id: id ?? this.id,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GArrangeRouteSketchesData_arrangeRouteSketches &&
            id == other.id &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, G__typename);
  }

  @override
  String toString() {
    return 'GArrangeRouteSketchesData_arrangeRouteSketches(id: $id, G__typename: $G__typename)';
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

class GAddOfficialRouteLayerData {
  const GAddOfficialRouteLayerData({
    required this.addOfficialRouteLayer,
    this.G__typename = 'Mutation',
  });

  factory GAddOfficialRouteLayerData.fromJson(Map<String, dynamic> json) {
    return GAddOfficialRouteLayerData(
      addOfficialRouteLayer: GRouteSketchFieldsData.fromJson(
          (json['addOfficialRouteLayer'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GRouteSketchFieldsData addOfficialRouteLayer;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['addOfficialRouteLayer'] = this.addOfficialRouteLayer.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAddOfficialRouteLayerData copyWith({
    GRouteSketchFieldsData? addOfficialRouteLayer,
    String? G__typename,
  }) {
    return GAddOfficialRouteLayerData(
      addOfficialRouteLayer:
          addOfficialRouteLayer ?? this.addOfficialRouteLayer,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddOfficialRouteLayerData &&
            addOfficialRouteLayer == other.addOfficialRouteLayer &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, addOfficialRouteLayer, G__typename);
  }

  @override
  String toString() {
    return 'GAddOfficialRouteLayerData(addOfficialRouteLayer: $addOfficialRouteLayer, G__typename: $G__typename)';
  }
}

class GRouteLayerData {
  const GRouteLayerData({
    required this.routeLayer,
    this.G__typename = 'Mutation',
  });

  factory GRouteLayerData.fromJson(Map<String, dynamic> json) {
    return GRouteLayerData(
      routeLayer: GRouteLayerData_routeLayer.fromJson(
          (json['routeLayer'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GRouteLayerData_routeLayer routeLayer;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeLayer'] = this.routeLayer.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteLayerData copyWith({
    GRouteLayerData_routeLayer? routeLayer,
    String? G__typename,
  }) {
    return GRouteLayerData(
      routeLayer: routeLayer ?? this.routeLayer,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteLayerData &&
            routeLayer == other.routeLayer &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, routeLayer, G__typename);
  }

  @override
  String toString() {
    return 'GRouteLayerData(routeLayer: $routeLayer, G__typename: $G__typename)';
  }
}

class GRouteLayerData_routeLayer {
  const GRouteLayerData_routeLayer({
    required this.sketch,
    this.refinementError,
    required this.routeChanged,
    this.G__typename = 'RoutedLayerType',
  });

  factory GRouteLayerData_routeLayer.fromJson(Map<String, dynamic> json) {
    return GRouteLayerData_routeLayer(
      sketch: GRouteSketchFieldsData.fromJson(
          (json['sketch'] as Map<String, dynamic>)),
      refinementError: json['refinementError'] == null
          ? null
          : _i1.GRefinementFailure.fromJson(
              (json['refinementError'] as String)),
      routeChanged: (json['routeChanged'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final GRouteSketchFieldsData sketch;

  final _i1.GRefinementFailure? refinementError;

  final bool routeChanged;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['sketch'] = this.sketch.toJson();
    final _$refinementErrorValue = this.refinementError;
    _$result['refinementError'] =
        _$refinementErrorValue == null ? null : _$refinementErrorValue.toJson();
    _$result['routeChanged'] = this.routeChanged;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRouteLayerData_routeLayer copyWith({
    GRouteSketchFieldsData? sketch,
    _i1.GRefinementFailure? refinementError,
    bool refinementErrorIsSet = false,
    bool? routeChanged,
    String? G__typename,
  }) {
    return GRouteLayerData_routeLayer(
      sketch: sketch ?? this.sketch,
      refinementError: refinementError != null || refinementErrorIsSet
          ? refinementError
          : this.refinementError,
      routeChanged: routeChanged ?? this.routeChanged,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteLayerData_routeLayer &&
            sketch == other.sketch &&
            refinementError == other.refinementError &&
            routeChanged == other.routeChanged &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, sketch, refinementError, routeChanged, G__typename);
  }

  @override
  String toString() {
    return 'GRouteLayerData_routeLayer(sketch: $sketch, refinementError: $refinementError, routeChanged: $routeChanged, G__typename: $G__typename)';
  }
}

class GFetchRouteCompositionsData {
  const GFetchRouteCompositionsData({
    required this.routeCompositions,
    this.G__typename = 'Query',
  });

  factory GFetchRouteCompositionsData.fromJson(Map<String, dynamic> json) {
    return GFetchRouteCompositionsData(
      routeCompositions: (json['routeCompositions'] as List<dynamic>)
          .map((_$e) => GRouteCompositionFieldsData.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GRouteCompositionFieldsData> routeCompositions;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['routeCompositions'] =
        this.routeCompositions.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GFetchRouteCompositionsData copyWith({
    List<GRouteCompositionFieldsData>? routeCompositions,
    String? G__typename,
  }) {
    return GFetchRouteCompositionsData(
      routeCompositions: routeCompositions ?? this.routeCompositions,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFetchRouteCompositionsData &&
            _gqlUtils.listEquals(routeCompositions, other.routeCompositions) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(routeCompositions), G__typename);
  }

  @override
  String toString() {
    return 'GFetchRouteCompositionsData(routeCompositions: $routeCompositions, G__typename: $G__typename)';
  }
}

class GSaveRouteCompositionData {
  const GSaveRouteCompositionData({
    required this.saveRouteComposition,
    this.G__typename = 'Mutation',
  });

  factory GSaveRouteCompositionData.fromJson(Map<String, dynamic> json) {
    return GSaveRouteCompositionData(
      saveRouteComposition:
          GSaveRouteCompositionData_saveRouteComposition.fromJson(
              (json['saveRouteComposition'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GSaveRouteCompositionData_saveRouteComposition saveRouteComposition;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['saveRouteComposition'] = this.saveRouteComposition.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSaveRouteCompositionData copyWith({
    GSaveRouteCompositionData_saveRouteComposition? saveRouteComposition,
    String? G__typename,
  }) {
    return GSaveRouteCompositionData(
      saveRouteComposition: saveRouteComposition ?? this.saveRouteComposition,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSaveRouteCompositionData &&
            saveRouteComposition == other.saveRouteComposition &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, saveRouteComposition, G__typename);
  }

  @override
  String toString() {
    return 'GSaveRouteCompositionData(saveRouteComposition: $saveRouteComposition, G__typename: $G__typename)';
  }
}

class GSaveRouteCompositionData_saveRouteComposition {
  const GSaveRouteCompositionData_saveRouteComposition({
    required this.id,
    this.G__typename = 'RouteComposition',
  });

  factory GSaveRouteCompositionData_saveRouteComposition.fromJson(
      Map<String, dynamic> json) {
    return GSaveRouteCompositionData_saveRouteComposition(
      id: (json['id'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSaveRouteCompositionData_saveRouteComposition copyWith({
    String? id,
    String? G__typename,
  }) {
    return GSaveRouteCompositionData_saveRouteComposition(
      id: id ?? this.id,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSaveRouteCompositionData_saveRouteComposition &&
            id == other.id &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, G__typename);
  }

  @override
  String toString() {
    return 'GSaveRouteCompositionData_saveRouteComposition(id: $id, G__typename: $G__typename)';
  }
}

class GDeleteRouteCompositionData {
  const GDeleteRouteCompositionData({
    required this.deleteRouteComposition,
    this.G__typename = 'Mutation',
  });

  factory GDeleteRouteCompositionData.fromJson(Map<String, dynamic> json) {
    return GDeleteRouteCompositionData(
      deleteRouteComposition: (json['deleteRouteComposition'] as bool),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool deleteRouteComposition;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['deleteRouteComposition'] = this.deleteRouteComposition;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GDeleteRouteCompositionData copyWith({
    bool? deleteRouteComposition,
    String? G__typename,
  }) {
    return GDeleteRouteCompositionData(
      deleteRouteComposition:
          deleteRouteComposition ?? this.deleteRouteComposition,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDeleteRouteCompositionData &&
            deleteRouteComposition == other.deleteRouteComposition &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, deleteRouteComposition, G__typename);
  }

  @override
  String toString() {
    return 'GDeleteRouteCompositionData(deleteRouteComposition: $deleteRouteComposition, G__typename: $G__typename)';
  }
}

class GFollowRouteCompositionData {
  const GFollowRouteCompositionData({
    this.followRouteComposition,
    this.G__typename = 'Mutation',
  });

  factory GFollowRouteCompositionData.fromJson(Map<String, dynamic> json) {
    return GFollowRouteCompositionData(
      followRouteComposition: json['followRouteComposition'] == null
          ? null
          : GFollowRouteCompositionData_followRouteComposition.fromJson(
              (json['followRouteComposition'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GFollowRouteCompositionData_followRouteComposition?
      followRouteComposition;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$followRouteCompositionValue = this.followRouteComposition;
    _$result['followRouteComposition'] = _$followRouteCompositionValue == null
        ? null
        : _$followRouteCompositionValue.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GFollowRouteCompositionData copyWith({
    GFollowRouteCompositionData_followRouteComposition? followRouteComposition,
    bool followRouteCompositionIsSet = false,
    String? G__typename,
  }) {
    return GFollowRouteCompositionData(
      followRouteComposition:
          followRouteComposition != null || followRouteCompositionIsSet
              ? followRouteComposition
              : this.followRouteComposition,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFollowRouteCompositionData &&
            followRouteComposition == other.followRouteComposition &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, followRouteComposition, G__typename);
  }

  @override
  String toString() {
    return 'GFollowRouteCompositionData(followRouteComposition: $followRouteComposition, G__typename: $G__typename)';
  }
}

class GFollowRouteCompositionData_followRouteComposition {
  const GFollowRouteCompositionData_followRouteComposition({
    required this.id,
    this.G__typename = 'RouteComposition',
  });

  factory GFollowRouteCompositionData_followRouteComposition.fromJson(
      Map<String, dynamic> json) {
    return GFollowRouteCompositionData_followRouteComposition(
      id: (json['id'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GFollowRouteCompositionData_followRouteComposition copyWith({
    String? id,
    String? G__typename,
  }) {
    return GFollowRouteCompositionData_followRouteComposition(
      id: id ?? this.id,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GFollowRouteCompositionData_followRouteComposition &&
            id == other.id &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, G__typename);
  }

  @override
  String toString() {
    return 'GFollowRouteCompositionData_followRouteComposition(id: $id, G__typename: $G__typename)';
  }
}
