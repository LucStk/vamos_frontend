// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

abstract class GGpsConfrontationFields {
  String get layerId;
  bool get itinerary;
  _i1.GLatLng? get reached;
  List<GGpsConfrontationFields_detours> get detours;
  String get G__typename;
}

abstract class GGpsConfrontationFields_detours {
  _i1.GLatLng get start;
  _i1.GLatLng? get end;
  List<_i1.GLatLng> get points;
  String get G__typename;
}

class GGpsConfrontationFieldsData implements GGpsConfrontationFields {
  const GGpsConfrontationFieldsData({
    required this.layerId,
    required this.itinerary,
    this.reached,
    required this.detours,
    this.G__typename = 'GpsConfrontation',
  });

  factory GGpsConfrontationFieldsData.fromJson(Map<String, dynamic> json) {
    return GGpsConfrontationFieldsData(
      layerId: (json['layerId'] as String),
      itinerary: (json['itinerary'] as bool),
      reached: json['reached'] == null
          ? null
          : _i1.GLatLngData.fromJson((json['reached'] as Map<String, dynamic>)),
      detours: (json['detours'] as List<dynamic>)
          .map((_$e) => GGpsConfrontationFieldsData_detours.fromJson(
              (_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final String layerId;

  final bool itinerary;

  final _i1.GLatLngData? reached;

  final List<GGpsConfrontationFieldsData_detours> detours;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['layerId'] = this.layerId;
    _$result['itinerary'] = this.itinerary;
    final _$reachedValue = this.reached;
    _$result['reached'] =
        _$reachedValue == null ? null : _$reachedValue.toJson();
    _$result['detours'] = this.detours.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GGpsConfrontationFieldsData copyWith({
    String? layerId,
    bool? itinerary,
    _i1.GLatLngData? reached,
    bool reachedIsSet = false,
    List<GGpsConfrontationFieldsData_detours>? detours,
    String? G__typename,
  }) {
    return GGpsConfrontationFieldsData(
      layerId: layerId ?? this.layerId,
      itinerary: itinerary ?? this.itinerary,
      reached: reached != null || reachedIsSet ? reached : this.reached,
      detours: detours ?? this.detours,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GGpsConfrontationFieldsData &&
            layerId == other.layerId &&
            itinerary == other.itinerary &&
            reached == other.reached &&
            _gqlUtils.listEquals(detours, other.detours) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, layerId, itinerary, reached,
        _gqlUtils.listHash(detours), G__typename);
  }

  @override
  String toString() {
    return 'GGpsConfrontationFieldsData(layerId: $layerId, itinerary: $itinerary, reached: $reached, detours: $detours, G__typename: $G__typename)';
  }
}

class GGpsConfrontationFieldsData_detours
    implements GGpsConfrontationFields_detours {
  const GGpsConfrontationFieldsData_detours({
    required this.start,
    this.end,
    required this.points,
    this.G__typename = 'GpsDetour',
  });

  factory GGpsConfrontationFieldsData_detours.fromJson(
      Map<String, dynamic> json) {
    return GGpsConfrontationFieldsData_detours(
      start: _i1.GLatLngData.fromJson((json['start'] as Map<String, dynamic>)),
      end: json['end'] == null
          ? null
          : _i1.GLatLngData.fromJson((json['end'] as Map<String, dynamic>)),
      points: (json['points'] as List<dynamic>)
          .map((_$e) => _i1.GLatLngData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final _i1.GLatLngData start;

  final _i1.GLatLngData? end;

  final List<_i1.GLatLngData> points;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['start'] = this.start.toJson();
    final _$endValue = this.end;
    _$result['end'] = _$endValue == null ? null : _$endValue.toJson();
    _$result['points'] = this.points.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GGpsConfrontationFieldsData_detours copyWith({
    _i1.GLatLngData? start,
    _i1.GLatLngData? end,
    bool endIsSet = false,
    List<_i1.GLatLngData>? points,
    String? G__typename,
  }) {
    return GGpsConfrontationFieldsData_detours(
      start: start ?? this.start,
      end: end != null || endIsSet ? end : this.end,
      points: points ?? this.points,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GGpsConfrontationFieldsData_detours &&
            start == other.start &&
            end == other.end &&
            _gqlUtils.listEquals(points, other.points) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType, start, end, _gqlUtils.listHash(points), G__typename);
  }

  @override
  String toString() {
    return 'GGpsConfrontationFieldsData_detours(start: $start, end: $end, points: $points, G__typename: $G__typename)';
  }
}

class GRecordGpsLayerData {
  const GRecordGpsLayerData({
    required this.recordGpsLayer,
    this.G__typename = 'Mutation',
  });

  factory GRecordGpsLayerData.fromJson(Map<String, dynamic> json) {
    return GRecordGpsLayerData(
      recordGpsLayer: GGpsConfrontationFieldsData.fromJson(
          (json['recordGpsLayer'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GGpsConfrontationFieldsData recordGpsLayer;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['recordGpsLayer'] = this.recordGpsLayer.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GRecordGpsLayerData copyWith({
    GGpsConfrontationFieldsData? recordGpsLayer,
    String? G__typename,
  }) {
    return GRecordGpsLayerData(
      recordGpsLayer: recordGpsLayer ?? this.recordGpsLayer,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRecordGpsLayerData &&
            recordGpsLayer == other.recordGpsLayer &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, recordGpsLayer, G__typename);
  }

  @override
  String toString() {
    return 'GRecordGpsLayerData(recordGpsLayer: $recordGpsLayer, G__typename: $G__typename)';
  }
}

class GGpsConfrontationData {
  const GGpsConfrontationData({
    required this.gpsConfrontation,
    this.G__typename = 'Query',
  });

  factory GGpsConfrontationData.fromJson(Map<String, dynamic> json) {
    return GGpsConfrontationData(
      gpsConfrontation: GGpsConfrontationFieldsData.fromJson(
          (json['gpsConfrontation'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GGpsConfrontationFieldsData gpsConfrontation;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['gpsConfrontation'] = this.gpsConfrontation.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GGpsConfrontationData copyWith({
    GGpsConfrontationFieldsData? gpsConfrontation,
    String? G__typename,
  }) {
    return GGpsConfrontationData(
      gpsConfrontation: gpsConfrontation ?? this.gpsConfrontation,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GGpsConfrontationData &&
            gpsConfrontation == other.gpsConfrontation &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, gpsConfrontation, G__typename);
  }

  @override
  String toString() {
    return 'GGpsConfrontationData(gpsConfrontation: $gpsConfrontation, G__typename: $G__typename)';
  }
}

class GAdoptGpsDetourData {
  const GAdoptGpsDetourData({
    required this.adoptGpsDetour,
    this.G__typename = 'Mutation',
  });

  factory GAdoptGpsDetourData.fromJson(Map<String, dynamic> json) {
    return GAdoptGpsDetourData(
      adoptGpsDetour: GGpsConfrontationFieldsData.fromJson(
          (json['adoptGpsDetour'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final GGpsConfrontationFieldsData adoptGpsDetour;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['adoptGpsDetour'] = this.adoptGpsDetour.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GAdoptGpsDetourData copyWith({
    GGpsConfrontationFieldsData? adoptGpsDetour,
    String? G__typename,
  }) {
    return GAdoptGpsDetourData(
      adoptGpsDetour: adoptGpsDetour ?? this.adoptGpsDetour,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAdoptGpsDetourData &&
            adoptGpsDetour == other.adoptGpsDetour &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, adoptGpsDetour, G__typename);
  }

  @override
  String toString() {
    return 'GAdoptGpsDetourData(adoptGpsDetour: $adoptGpsDetour, G__typename: $G__typename)';
  }
}
