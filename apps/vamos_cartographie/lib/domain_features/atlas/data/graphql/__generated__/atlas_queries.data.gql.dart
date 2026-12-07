// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i2;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/domain_features/trip/data/graphql/__generated__/trip_fields.data.gql.dart'
    as _i3;

abstract class GTerritory {
  String get id;
  String get name;
  _i1.GTerritoryLevel get level;
  String? get parentId;
  _i2.GBounds get bounds;
  List<List<double>>? get outline;
  int? get colorIndex;
  String get G__typename;
}

class GTerritoryData implements GTerritory {
  const GTerritoryData({
    required this.id,
    required this.name,
    required this.level,
    this.parentId,
    required this.bounds,
    this.outline,
    this.colorIndex,
    this.G__typename = 'TerritoryType',
  });

  factory GTerritoryData.fromJson(Map<String, dynamic> json) {
    return GTerritoryData(
      id: (json['id'] as String),
      name: (json['name'] as String),
      level: _i1.GTerritoryLevel.fromJson((json['level'] as String)),
      parentId: json['parentId'] == null ? null : (json['parentId'] as String),
      bounds:
          _i2.GBoundsData.fromJson((json['bounds'] as Map<String, dynamic>)),
      outline: json['outline'] == null
          ? null
          : (json['outline'] as List<dynamic>)
              .map((_$e) => (_$e as List<dynamic>)
                  .map((_$e) => (_$e as num).toDouble())
                  .toList())
              .toList(),
      colorIndex:
          json['colorIndex'] == null ? null : (json['colorIndex'] as int),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String name;

  final _i1.GTerritoryLevel level;

  final String? parentId;

  final _i2.GBoundsData bounds;

  final List<List<double>>? outline;

  final int? colorIndex;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['name'] = this.name;
    _$result['level'] = this.level.toJson();
    final _$parentIdValue = this.parentId;
    _$result['parentId'] = _$parentIdValue == null ? null : _$parentIdValue;
    _$result['bounds'] = this.bounds.toJson();
    final _$outlineValue = this.outline;
    _$result['outline'] = _$outlineValue == null
        ? null
        : _$outlineValue.map((_$e) => _$e.map((_$e) => _$e).toList()).toList();
    final _$colorIndexValue = this.colorIndex;
    _$result['colorIndex'] =
        _$colorIndexValue == null ? null : _$colorIndexValue;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryData copyWith({
    String? id,
    String? name,
    _i1.GTerritoryLevel? level,
    String? parentId,
    bool parentIdIsSet = false,
    _i2.GBoundsData? bounds,
    List<List<double>>? outline,
    bool outlineIsSet = false,
    int? colorIndex,
    bool colorIndexIsSet = false,
    String? G__typename,
  }) {
    return GTerritoryData(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      parentId: parentId != null || parentIdIsSet ? parentId : this.parentId,
      bounds: bounds ?? this.bounds,
      outline: outline != null || outlineIsSet ? outline : this.outline,
      colorIndex:
          colorIndex != null || colorIndexIsSet ? colorIndex : this.colorIndex,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryData &&
            id == other.id &&
            name == other.name &&
            level == other.level &&
            parentId == other.parentId &&
            bounds == other.bounds &&
            _gqlUtils.listEqualsDeep(outline, other.outline) &&
            colorIndex == other.colorIndex &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, level, parentId, bounds,
        _gqlUtils.listHashDeep(outline), colorIndex, G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryData(id: $id, name: $name, level: $level, parentId: $parentId, bounds: $bounds, outline: $outline, colorIndex: $colorIndex, G__typename: $G__typename)';
  }
}

class GTerritoryAtlasData {
  const GTerritoryAtlasData({
    required this.territoryAtlas,
    this.G__typename = 'Query',
  });

  factory GTerritoryAtlasData.fromJson(Map<String, dynamic> json) {
    return GTerritoryAtlasData(
      territoryAtlas: GTerritoryAtlasData_territoryAtlas.fromJson(
          (json['territoryAtlas'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GTerritoryAtlasData_territoryAtlas territoryAtlas;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['territoryAtlas'] = this.territoryAtlas.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryAtlasData copyWith({
    GTerritoryAtlasData_territoryAtlas? territoryAtlas,
    String? G__typename,
  }) {
    return GTerritoryAtlasData(
      territoryAtlas: territoryAtlas ?? this.territoryAtlas,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryAtlasData &&
            territoryAtlas == other.territoryAtlas &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, territoryAtlas, G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryAtlasData(territoryAtlas: $territoryAtlas, G__typename: $G__typename)';
  }
}

class GTerritoryAtlasData_territoryAtlas {
  const GTerritoryAtlasData_territoryAtlas({
    required this.version,
    required this.territories,
    this.G__typename = 'TerritoryAtlasType',
  });

  factory GTerritoryAtlasData_territoryAtlas.fromJson(
      Map<String, dynamic> json) {
    return GTerritoryAtlasData_territoryAtlas(
      version: (json['version'] as String),
      territories: (json['territories'] as List<dynamic>)
          .map((_$e) => GTerritoryAtlasData_territoryAtlas_territories.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final String version;

  final List<GTerritoryAtlasData_territoryAtlas_territories> territories;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['version'] = this.version;
    _$result['territories'] =
        this.territories.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryAtlasData_territoryAtlas copyWith({
    String? version,
    List<GTerritoryAtlasData_territoryAtlas_territories>? territories,
    String? G__typename,
  }) {
    return GTerritoryAtlasData_territoryAtlas(
      version: version ?? this.version,
      territories: territories ?? this.territories,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryAtlasData_territoryAtlas &&
            version == other.version &&
            _gqlUtils.listEquals(territories, other.territories) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, version, _gqlUtils.listHash(territories), G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryAtlasData_territoryAtlas(version: $version, territories: $territories, G__typename: $G__typename)';
  }
}

class GTerritoryAtlasData_territoryAtlas_territories {
  const GTerritoryAtlasData_territoryAtlas_territories({
    required this.id,
    this.parentId,
    required this.name,
    required this.level,
    required this.bounds,
    required this.colorIndex,
    this.G__typename = 'AtlasTerritoryType',
  });

  factory GTerritoryAtlasData_territoryAtlas_territories.fromJson(
      Map<String, dynamic> json) {
    return GTerritoryAtlasData_territoryAtlas_territories(
      id: (json['id'] as String),
      parentId: json['parentId'] == null ? null : (json['parentId'] as String),
      name: (json['name'] as String),
      level: _i1.GTerritoryLevel.fromJson((json['level'] as String)),
      bounds:
          _i2.GBoundsData.fromJson((json['bounds'] as Map<String, dynamic>)),
      colorIndex: (json['colorIndex'] as int),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String? parentId;

  final String name;

  final _i1.GTerritoryLevel level;

  final _i2.GBoundsData bounds;

  final int colorIndex;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    final _$parentIdValue = this.parentId;
    _$result['parentId'] = _$parentIdValue == null ? null : _$parentIdValue;
    _$result['name'] = this.name;
    _$result['level'] = this.level.toJson();
    _$result['bounds'] = this.bounds.toJson();
    _$result['colorIndex'] = this.colorIndex;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryAtlasData_territoryAtlas_territories copyWith({
    String? id,
    String? parentId,
    bool parentIdIsSet = false,
    String? name,
    _i1.GTerritoryLevel? level,
    _i2.GBoundsData? bounds,
    int? colorIndex,
    String? G__typename,
  }) {
    return GTerritoryAtlasData_territoryAtlas_territories(
      id: id ?? this.id,
      parentId: parentId != null || parentIdIsSet ? parentId : this.parentId,
      name: name ?? this.name,
      level: level ?? this.level,
      bounds: bounds ?? this.bounds,
      colorIndex: colorIndex ?? this.colorIndex,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryAtlasData_territoryAtlas_territories &&
            id == other.id &&
            parentId == other.parentId &&
            name == other.name &&
            level == other.level &&
            bounds == other.bounds &&
            colorIndex == other.colorIndex &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, parentId, name, level, bounds,
        colorIndex, G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryAtlasData_territoryAtlas_territories(id: $id, parentId: $parentId, name: $name, level: $level, bounds: $bounds, colorIndex: $colorIndex, G__typename: $G__typename)';
  }
}

class GTerritoryShapesData {
  const GTerritoryShapesData({
    required this.territoryShapes,
    this.G__typename = 'Query',
  });

  factory GTerritoryShapesData.fromJson(Map<String, dynamic> json) {
    return GTerritoryShapesData(
      territoryShapes: GTerritoryShapesData_territoryShapes.fromJson(
          (json['territoryShapes'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GTerritoryShapesData_territoryShapes territoryShapes;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['territoryShapes'] = this.territoryShapes.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryShapesData copyWith({
    GTerritoryShapesData_territoryShapes? territoryShapes,
    String? G__typename,
  }) {
    return GTerritoryShapesData(
      territoryShapes: territoryShapes ?? this.territoryShapes,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryShapesData &&
            territoryShapes == other.territoryShapes &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, territoryShapes, G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryShapesData(territoryShapes: $territoryShapes, G__typename: $G__typename)';
  }
}

class GTerritoryShapesData_territoryShapes {
  const GTerritoryShapesData_territoryShapes({
    required this.version,
    required this.shapes,
    this.G__typename = 'TerritoryShapesType',
  });

  factory GTerritoryShapesData_territoryShapes.fromJson(
      Map<String, dynamic> json) {
    return GTerritoryShapesData_territoryShapes(
      version: (json['version'] as String),
      shapes: (json['shapes'] as List<dynamic>)
          .map((_$e) => GTerritoryShapesData_territoryShapes_shapes.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final String version;

  final List<GTerritoryShapesData_territoryShapes_shapes> shapes;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['version'] = this.version;
    _$result['shapes'] = this.shapes.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryShapesData_territoryShapes copyWith({
    String? version,
    List<GTerritoryShapesData_territoryShapes_shapes>? shapes,
    String? G__typename,
  }) {
    return GTerritoryShapesData_territoryShapes(
      version: version ?? this.version,
      shapes: shapes ?? this.shapes,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryShapesData_territoryShapes &&
            version == other.version &&
            _gqlUtils.listEquals(shapes, other.shapes) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, version, _gqlUtils.listHash(shapes), G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryShapesData_territoryShapes(version: $version, shapes: $shapes, G__typename: $G__typename)';
  }
}

class GTerritoryShapesData_territoryShapes_shapes {
  const GTerritoryShapesData_territoryShapes_shapes({
    required this.id,
    required this.shape,
    this.G__typename = 'TerritoryShapeType',
  });

  factory GTerritoryShapesData_territoryShapes_shapes.fromJson(
      Map<String, dynamic> json) {
    return GTerritoryShapesData_territoryShapes_shapes(
      id: (json['id'] as String),
      shape: (json['shape'] as List<dynamic>)
          .map((_$e) => (_$e as List<dynamic>)
              .map((_$e) => (_$e as List<dynamic>)
                  .map((_$e) => (_$e as num).toDouble())
                  .toList())
              .toList())
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final List<List<List<double>>> shape;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['shape'] = this
        .shape
        .map((_$e) => _$e.map((_$e) => _$e.map((_$e) => _$e).toList()).toList())
        .toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTerritoryShapesData_territoryShapes_shapes copyWith({
    String? id,
    List<List<List<double>>>? shape,
    String? G__typename,
  }) {
    return GTerritoryShapesData_territoryShapes_shapes(
      id: id ?? this.id,
      shape: shape ?? this.shape,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTerritoryShapesData_territoryShapes_shapes &&
            id == other.id &&
            _gqlUtils.listEqualsDeep(shape, other.shape) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, id, _gqlUtils.listHashDeep(shape), G__typename);
  }

  @override
  String toString() {
    return 'GTerritoryShapesData_territoryShapes_shapes(id: $id, shape: $shape, G__typename: $G__typename)';
  }
}

class GAtlasPlateData {
  const GAtlasPlateData({
    this.atlasPlate,
    this.G__typename = 'Query',
  });

  factory GAtlasPlateData.fromJson(Map<String, dynamic> json) {
    return GAtlasPlateData(
      atlasPlate: json['atlasPlate'] == null
          ? null
          : GAtlasPlateData_atlasPlate.fromJson(
              (json['atlasPlate'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GAtlasPlateData_atlasPlate? atlasPlate;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$atlasPlateValue = this.atlasPlate;
    _$result['atlasPlate'] =
        _$atlasPlateValue == null ? null : _$atlasPlateValue.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAtlasPlateData copyWith({
    GAtlasPlateData_atlasPlate? atlasPlate,
    bool atlasPlateIsSet = false,
    String? G__typename,
  }) {
    return GAtlasPlateData(
      atlasPlate:
          atlasPlate != null || atlasPlateIsSet ? atlasPlate : this.atlasPlate,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAtlasPlateData &&
            atlasPlate == other.atlasPlate &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, atlasPlate, G__typename);
  }

  @override
  String toString() {
    return 'GAtlasPlateData(atlasPlate: $atlasPlate, G__typename: $G__typename)';
  }
}

class GAtlasPlateData_atlasPlate {
  const GAtlasPlateData_atlasPlate({
    required this.frame,
    required this.ancestors,
    required this.children,
    required this.surroundings,
    this.G__typename = 'AtlasPlateType',
  });

  factory GAtlasPlateData_atlasPlate.fromJson(Map<String, dynamic> json) {
    return GAtlasPlateData_atlasPlate(
      frame: GTerritoryData.fromJson((json['frame'] as Map<String, dynamic>)),
      ancestors: (json['ancestors'] as List<dynamic>)
          .map((_$e) => GTerritoryData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      children: (json['children'] as List<dynamic>)
          .map((_$e) => GTerritoryData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      surroundings: (json['surroundings'] as List<dynamic>)
          .map((_$e) => GTerritoryData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final GTerritoryData frame;

  final List<GTerritoryData> ancestors;

  final List<GTerritoryData> children;

  final List<GTerritoryData> surroundings;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['frame'] = this.frame.toJson();
    _$result['ancestors'] = this.ancestors.map((_$e) => _$e.toJson()).toList();
    _$result['children'] = this.children.map((_$e) => _$e.toJson()).toList();
    _$result['surroundings'] =
        this.surroundings.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAtlasPlateData_atlasPlate copyWith({
    GTerritoryData? frame,
    List<GTerritoryData>? ancestors,
    List<GTerritoryData>? children,
    List<GTerritoryData>? surroundings,
    String? G__typename,
  }) {
    return GAtlasPlateData_atlasPlate(
      frame: frame ?? this.frame,
      ancestors: ancestors ?? this.ancestors,
      children: children ?? this.children,
      surroundings: surroundings ?? this.surroundings,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAtlasPlateData_atlasPlate &&
            frame == other.frame &&
            _gqlUtils.listEquals(ancestors, other.ancestors) &&
            _gqlUtils.listEquals(children, other.children) &&
            _gqlUtils.listEquals(surroundings, other.surroundings) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        frame,
        _gqlUtils.listHash(ancestors),
        _gqlUtils.listHash(children),
        _gqlUtils.listHash(surroundings),
        G__typename);
  }

  @override
  String toString() {
    return 'GAtlasPlateData_atlasPlate(frame: $frame, ancestors: $ancestors, children: $children, surroundings: $surroundings, G__typename: $G__typename)';
  }
}

class GTripsInTerritoriesData {
  const GTripsInTerritoriesData({
    required this.tripsInTerritories,
    this.G__typename = 'Query',
  });

  factory GTripsInTerritoriesData.fromJson(Map<String, dynamic> json) {
    return GTripsInTerritoriesData(
      tripsInTerritories: GTripsInTerritoriesData_tripsInTerritories.fromJson(
          (json['tripsInTerritories'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GTripsInTerritoriesData_tripsInTerritories tripsInTerritories;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['tripsInTerritories'] = this.tripsInTerritories.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripsInTerritoriesData copyWith({
    GTripsInTerritoriesData_tripsInTerritories? tripsInTerritories,
    String? G__typename,
  }) {
    return GTripsInTerritoriesData(
      tripsInTerritories: tripsInTerritories ?? this.tripsInTerritories,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripsInTerritoriesData &&
            tripsInTerritories == other.tripsInTerritories &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, tripsInTerritories, G__typename);
  }

  @override
  String toString() {
    return 'GTripsInTerritoriesData(tripsInTerritories: $tripsInTerritories, G__typename: $G__typename)';
  }
}

class GTripsInTerritoriesData_tripsInTerritories {
  const GTripsInTerritoriesData_tripsInTerritories({
    required this.totalCount,
    required this.hasMore,
    required this.trips,
    this.G__typename = 'AtlasPageType',
  });

  factory GTripsInTerritoriesData_tripsInTerritories.fromJson(
      Map<String, dynamic> json) {
    return GTripsInTerritoriesData_tripsInTerritories(
      totalCount: (json['totalCount'] as int),
      hasMore: (json['hasMore'] as bool),
      trips: (json['trips'] as List<dynamic>)
          .map((_$e) =>
              GTripsInTerritoriesData_tripsInTerritories_trips.fromJson(
                  (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final int totalCount;

  final bool hasMore;

  final List<GTripsInTerritoriesData_tripsInTerritories_trips> trips;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['totalCount'] = this.totalCount;
    _$result['hasMore'] = this.hasMore;
    _$result['trips'] = this.trips.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripsInTerritoriesData_tripsInTerritories copyWith({
    int? totalCount,
    bool? hasMore,
    List<GTripsInTerritoriesData_tripsInTerritories_trips>? trips,
    String? G__typename,
  }) {
    return GTripsInTerritoriesData_tripsInTerritories(
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripsInTerritoriesData_tripsInTerritories &&
            totalCount == other.totalCount &&
            hasMore == other.hasMore &&
            _gqlUtils.listEquals(trips, other.trips) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, totalCount, hasMore,
        _gqlUtils.listHash(trips), G__typename);
  }

  @override
  String toString() {
    return 'GTripsInTerritoriesData_tripsInTerritories(totalCount: $totalCount, hasMore: $hasMore, trips: $trips, G__typename: $G__typename)';
  }
}

class GTripsInTerritoriesData_tripsInTerritories_trips {
  const GTripsInTerritoriesData_tripsInTerritories_trips({
    required this.score,
    required this.daysCount,
    required this.lengthM,
    this.mainMobility,
    required this.preview,
    required this.trip,
    this.G__typename = 'DiscoveredTripType',
  });

  factory GTripsInTerritoriesData_tripsInTerritories_trips.fromJson(
      Map<String, dynamic> json) {
    return GTripsInTerritoriesData_tripsInTerritories_trips(
      score: (json['score'] as num).toDouble(),
      daysCount: (json['daysCount'] as int),
      lengthM: (json['lengthM'] as num).toDouble(),
      mainMobility: json['mainMobility'] == null
          ? null
          : _i1.GMobilityType.fromJson((json['mainMobility'] as String)),
      preview: (json['preview'] as List<dynamic>)
          .map((_$e) => (_$e as List<dynamic>)
              .map((_$e) =>
                  _i2.GLatLngData.fromJson((_$e as Map<String, dynamic>)))
              .toList())
          .toList(),
      trip:
          _i3.GTripSummaryData.fromJson((json['trip'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final double score;

  final int daysCount;

  final double lengthM;

  final _i1.GMobilityType? mainMobility;

  final List<List<_i2.GLatLngData>> preview;

  final _i3.GTripSummaryData trip;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['score'] = this.score;
    _$result['daysCount'] = this.daysCount;
    _$result['lengthM'] = this.lengthM;
    final _$mainMobilityValue = this.mainMobility;
    _$result['mainMobility'] =
        _$mainMobilityValue == null ? null : _$mainMobilityValue.toJson();
    _$result['preview'] = this
        .preview
        .map((_$e) => _$e.map((_$e) => _$e.toJson()).toList())
        .toList();
    _$result['trip'] = this.trip.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripsInTerritoriesData_tripsInTerritories_trips copyWith({
    double? score,
    int? daysCount,
    double? lengthM,
    _i1.GMobilityType? mainMobility,
    bool mainMobilityIsSet = false,
    List<List<_i2.GLatLngData>>? preview,
    _i3.GTripSummaryData? trip,
    String? G__typename,
  }) {
    return GTripsInTerritoriesData_tripsInTerritories_trips(
      score: score ?? this.score,
      daysCount: daysCount ?? this.daysCount,
      lengthM: lengthM ?? this.lengthM,
      mainMobility: mainMobility != null || mainMobilityIsSet
          ? mainMobility
          : this.mainMobility,
      preview: preview ?? this.preview,
      trip: trip ?? this.trip,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripsInTerritoriesData_tripsInTerritories_trips &&
            score == other.score &&
            daysCount == other.daysCount &&
            lengthM == other.lengthM &&
            mainMobility == other.mainMobility &&
            _gqlUtils.listEqualsDeep(preview, other.preview) &&
            trip == other.trip &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, score, daysCount, lengthM, mainMobility,
        _gqlUtils.listHashDeep(preview), trip, G__typename);
  }

  @override
  String toString() {
    return 'GTripsInTerritoriesData_tripsInTerritories_trips(score: $score, daysCount: $daysCount, lengthM: $lengthM, mainMobility: $mainMobility, preview: $preview, trip: $trip, G__typename: $G__typename)';
  }
}

class GSearchTerritoriesData {
  const GSearchTerritoriesData({
    required this.searchTerritories,
    this.G__typename = 'Query',
  });

  factory GSearchTerritoriesData.fromJson(Map<String, dynamic> json) {
    return GSearchTerritoriesData(
      searchTerritories: (json['searchTerritories'] as List<dynamic>)
          .map((_$e) => GSearchTerritoriesData_searchTerritories.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final List<GSearchTerritoriesData_searchTerritories> searchTerritories;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['searchTerritories'] =
        this.searchTerritories.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSearchTerritoriesData copyWith({
    List<GSearchTerritoriesData_searchTerritories>? searchTerritories,
    String? G__typename,
  }) {
    return GSearchTerritoriesData(
      searchTerritories: searchTerritories ?? this.searchTerritories,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSearchTerritoriesData &&
            _gqlUtils.listEquals(searchTerritories, other.searchTerritories) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, _gqlUtils.listHash(searchTerritories), G__typename);
  }

  @override
  String toString() {
    return 'GSearchTerritoriesData(searchTerritories: $searchTerritories, G__typename: $G__typename)';
  }
}

class GSearchTerritoriesData_searchTerritories {
  const GSearchTerritoriesData_searchTerritories({
    required this.id,
    required this.name,
    required this.level,
    this.parentName,
    this.G__typename = 'TerritoryHitType',
  });

  factory GSearchTerritoriesData_searchTerritories.fromJson(
      Map<String, dynamic> json) {
    return GSearchTerritoriesData_searchTerritories(
      id: (json['id'] as String),
      name: (json['name'] as String),
      level: _i1.GTerritoryLevel.fromJson((json['level'] as String)),
      parentName:
          json['parentName'] == null ? null : (json['parentName'] as String),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String name;

  final _i1.GTerritoryLevel level;

  final String? parentName;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['name'] = this.name;
    _$result['level'] = this.level.toJson();
    final _$parentNameValue = this.parentName;
    _$result['parentName'] =
        _$parentNameValue == null ? null : _$parentNameValue;
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GSearchTerritoriesData_searchTerritories copyWith({
    String? id,
    String? name,
    _i1.GTerritoryLevel? level,
    String? parentName,
    bool parentNameIsSet = false,
    String? G__typename,
  }) {
    return GSearchTerritoriesData_searchTerritories(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      parentName:
          parentName != null || parentNameIsSet ? parentName : this.parentName,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSearchTerritoriesData_searchTerritories &&
            id == other.id &&
            name == other.name &&
            level == other.level &&
            parentName == other.parentName &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name, level, parentName, G__typename);
  }

  @override
  String toString() {
    return 'GSearchTerritoriesData_searchTerritories(id: $id, name: $name, level: $level, parentName: $parentName, G__typename: $G__typename)';
  }
}
