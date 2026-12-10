// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;

class GAddContentImageInput {
  const GAddContentImageInput({
    required this.container,
    required this.fileId,
    required this.caption,
  });

  factory GAddContentImageInput.fromJson(Map<String, dynamic> json) {
    return GAddContentImageInput(
      container: GContentContainerInput.fromJson(
          (json['container'] as Map<String, dynamic>)),
      fileId: (json['fileId'] as String),
      caption: (json['caption'] as String),
    );
  }

  final GContentContainerInput container;

  final String fileId;

  final String caption;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$containerValue = this.container;
    _$result['container'] = _$containerValue.toJson();
    final _$fileIdValue = this.fileId;
    _$result['fileId'] = _$fileIdValue;
    final _$captionValue = this.caption;
    _$result['caption'] = _$captionValue;
    return _$result;
  }

  GAddContentImageInput copyWith({
    GContentContainerInput? container,
    String? fileId,
    String? caption,
  }) {
    return GAddContentImageInput(
      container: container ?? this.container,
      fileId: fileId ?? this.fileId,
      caption: caption ?? this.caption,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentImageInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAddContentImageInput(container: $container, fileId: $fileId, caption: $caption)';
  }
}

class GAddContentNoteInput {
  const GAddContentNoteInput({
    required this.container,
    required this.title,
    required this.text,
  });

  factory GAddContentNoteInput.fromJson(Map<String, dynamic> json) {
    return GAddContentNoteInput(
      container: GContentContainerInput.fromJson(
          (json['container'] as Map<String, dynamic>)),
      title: (json['title'] as String),
      text: (json['text'] as String),
    );
  }

  final GContentContainerInput container;

  final String title;

  final String text;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$containerValue = this.container;
    _$result['container'] = _$containerValue.toJson();
    final _$titleValue = this.title;
    _$result['title'] = _$titleValue;
    final _$textValue = this.text;
    _$result['text'] = _$textValue;
    return _$result;
  }

  GAddContentNoteInput copyWith({
    GContentContainerInput? container,
    String? title,
    String? text,
  }) {
    return GAddContentNoteInput(
      container: container ?? this.container,
      title: title ?? this.title,
      text: text ?? this.text,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GAddContentNoteInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GAddContentNoteInput(container: $container, title: $title, text: $text)';
  }
}

enum GAnnotationType {
  UNDOCUMENTED_PATH,
  IMPASSABLE,
  HAZARD,
  SCENIC,
  gUnknownEnumValue;

  static GAnnotationType fromJson(String value) {
    switch (value) {
      case r'UNDOCUMENTED_PATH':
        return GAnnotationType.UNDOCUMENTED_PATH;
      case r'IMPASSABLE':
        return GAnnotationType.IMPASSABLE;
      case r'HAZARD':
        return GAnnotationType.HAZARD;
      case r'SCENIC':
        return GAnnotationType.SCENIC;
      default:
        return GAnnotationType.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GAnnotationType.UNDOCUMENTED_PATH:
        return r'UNDOCUMENTED_PATH';
      case GAnnotationType.IMPASSABLE:
        return r'IMPASSABLE';
      case GAnnotationType.HAZARD:
        return r'HAZARD';
      case GAnnotationType.SCENIC:
        return r'SCENIC';
      case GAnnotationType.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

enum GContentBlockKind {
  IMAGE,
  NOTE,
  gUnknownEnumValue;

  static GContentBlockKind fromJson(String value) {
    switch (value) {
      case r'IMAGE':
        return GContentBlockKind.IMAGE;
      case r'NOTE':
        return GContentBlockKind.NOTE;
      default:
        return GContentBlockKind.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GContentBlockKind.IMAGE:
        return r'IMAGE';
      case GContentBlockKind.NOTE:
        return r'NOTE';
      case GContentBlockKind.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GContentContainerInput {
  const GContentContainerInput({
    required this.type,
    required this.tripId,
    this.waypointId = const Value.absent(),
    this.stayId = const Value.absent(),
    required this.dayOffset,
    this.spanId = const Value.absent(),
  });

  factory GContentContainerInput.fromJson(Map<String, dynamic> json) {
    return GContentContainerInput(
      type: GContentContainerTypeEnum.fromJson((json['type'] as String)),
      tripId: (json['tripId'] as String),
      waypointId: json.containsKey('waypointId')
          ? Value.present(json['waypointId'] == null
              ? null
              : (json['waypointId'] as String))
          : Value.absent(),
      stayId: json.containsKey('stayId')
          ? Value.present(
              json['stayId'] == null ? null : (json['stayId'] as String))
          : Value.absent(),
      dayOffset: (json['dayOffset'] as int),
      spanId: json.containsKey('spanId')
          ? Value.present(
              json['spanId'] == null ? null : (json['spanId'] as String))
          : Value.absent(),
    );
  }

  final GContentContainerTypeEnum type;

  final String tripId;

  final Value<String> waypointId;

  final Value<String> stayId;

  final int dayOffset;

  final Value<String> spanId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$typeValue = this.type;
    _$result['type'] = _$typeValue.toJson();
    final _$tripIdValue = this.tripId;
    _$result['tripId'] = _$tripIdValue;
    final _$waypointIdValue = this.waypointId;
    if (_$waypointIdValue.isPresent) {
      final _$waypointIdRequired = _$waypointIdValue.requireValue;
      _$result['waypointId'] =
          _$waypointIdRequired == null ? null : _$waypointIdRequired;
    }
    final _$stayIdValue = this.stayId;
    if (_$stayIdValue.isPresent) {
      final _$stayIdRequired = _$stayIdValue.requireValue;
      _$result['stayId'] = _$stayIdRequired == null ? null : _$stayIdRequired;
    }
    final _$dayOffsetValue = this.dayOffset;
    _$result['dayOffset'] = _$dayOffsetValue;
    final _$spanIdValue = this.spanId;
    if (_$spanIdValue.isPresent) {
      final _$spanIdRequired = _$spanIdValue.requireValue;
      _$result['spanId'] = _$spanIdRequired == null ? null : _$spanIdRequired;
    }
    return _$result;
  }

  GContentContainerInput copyWith({
    GContentContainerTypeEnum? type,
    String? tripId,
    Value<String>? waypointId,
    Value<String>? stayId,
    int? dayOffset,
    Value<String>? spanId,
  }) {
    return GContentContainerInput(
      type: type ?? this.type,
      tripId: tripId ?? this.tripId,
      waypointId: waypointId ?? this.waypointId,
      stayId: stayId ?? this.stayId,
      dayOffset: dayOffset ?? this.dayOffset,
      spanId: spanId ?? this.spanId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GContentContainerInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GContentContainerInput(type: $type, tripId: $tripId, waypointId: $waypointId, stayId: $stayId, dayOffset: $dayOffset, spanId: $spanId)';
  }
}

enum GContentContainerTypeEnum {
  TRIP,
  WAYPOINT,
  DAY,
  RUN,
  gUnknownEnumValue;

  static GContentContainerTypeEnum fromJson(String value) {
    switch (value) {
      case r'TRIP':
        return GContentContainerTypeEnum.TRIP;
      case r'WAYPOINT':
        return GContentContainerTypeEnum.WAYPOINT;
      case r'DAY':
        return GContentContainerTypeEnum.DAY;
      case r'RUN':
        return GContentContainerTypeEnum.RUN;
      default:
        return GContentContainerTypeEnum.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GContentContainerTypeEnum.TRIP:
        return r'TRIP';
      case GContentContainerTypeEnum.WAYPOINT:
        return r'WAYPOINT';
      case GContentContainerTypeEnum.DAY:
        return r'DAY';
      case GContentContainerTypeEnum.RUN:
        return r'RUN';
      case GContentContainerTypeEnum.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GCreateMapAnnotationInput {
  const GCreateMapAnnotationInput({
    required this.annotationType,
    required this.description,
    this.point = const Value.absent(),
    this.line = const Value.absent(),
    this.tripId = const Value.absent(),
  });

  factory GCreateMapAnnotationInput.fromJson(Map<String, dynamic> json) {
    return GCreateMapAnnotationInput(
      annotationType:
          GAnnotationType.fromJson((json['annotationType'] as String)),
      description: (json['description'] as String),
      point: json.containsKey('point')
          ? Value.present(json['point'] == null
              ? null
              : GLatLngInput.fromJson((json['point'] as Map<String, dynamic>)))
          : Value.absent(),
      line: json.containsKey('line')
          ? Value.present(json['line'] == null
              ? null
              : (json['line'] as List<dynamic>)
                  .map((_$e) =>
                      GLatLngInput.fromJson((_$e as Map<String, dynamic>)))
                  .toList())
          : Value.absent(),
      tripId: json.containsKey('tripId')
          ? Value.present(
              json['tripId'] == null ? null : (json['tripId'] as String))
          : Value.absent(),
    );
  }

  final GAnnotationType annotationType;

  final String description;

  final Value<GLatLngInput> point;

  final Value<List<GLatLngInput>> line;

  final Value<String> tripId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$annotationTypeValue = this.annotationType;
    _$result['annotationType'] = _$annotationTypeValue.toJson();
    final _$descriptionValue = this.description;
    _$result['description'] = _$descriptionValue;
    final _$pointValue = this.point;
    if (_$pointValue.isPresent) {
      final _$pointRequired = _$pointValue.requireValue;
      _$result['point'] =
          _$pointRequired == null ? null : _$pointRequired.toJson();
    }
    final _$lineValue = this.line;
    if (_$lineValue.isPresent) {
      final _$lineRequired = _$lineValue.requireValue;
      _$result['line'] = _$lineRequired == null
          ? null
          : _$lineRequired.map((_$e) => _$e.toJson()).toList();
    }
    final _$tripIdValue = this.tripId;
    if (_$tripIdValue.isPresent) {
      final _$tripIdRequired = _$tripIdValue.requireValue;
      _$result['tripId'] = _$tripIdRequired == null ? null : _$tripIdRequired;
    }
    return _$result;
  }

  GCreateMapAnnotationInput copyWith({
    GAnnotationType? annotationType,
    String? description,
    Value<GLatLngInput>? point,
    Value<List<GLatLngInput>>? line,
    Value<String>? tripId,
  }) {
    return GCreateMapAnnotationInput(
      annotationType: annotationType ?? this.annotationType,
      description: description ?? this.description,
      point: point ?? this.point,
      line: line ?? this.line,
      tripId: tripId ?? this.tripId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GCreateMapAnnotationInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GCreateMapAnnotationInput(annotationType: $annotationType, description: $description, point: $point, line: $line, tripId: $tripId)';
  }
}

enum GCreateProfileErrorCode {
  USERNAME_ALREADY_TAKEN,
  INVALID_USERNAME,
  gUnknownEnumValue;

  static GCreateProfileErrorCode fromJson(String value) {
    switch (value) {
      case r'USERNAME_ALREADY_TAKEN':
        return GCreateProfileErrorCode.USERNAME_ALREADY_TAKEN;
      case r'INVALID_USERNAME':
        return GCreateProfileErrorCode.INVALID_USERNAME;
      default:
        return GCreateProfileErrorCode.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GCreateProfileErrorCode.USERNAME_ALREADY_TAKEN:
        return r'USERNAME_ALREADY_TAKEN';
      case GCreateProfileErrorCode.INVALID_USERNAME:
        return r'INVALID_USERNAME';
      case GCreateProfileErrorCode.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GDemoteRouteInput {
  const GDemoteRouteInput({
    required this.cut,
    this.sketchId = const Value.absent(),
    this.basedOn = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });

  factory GDemoteRouteInput.fromJson(Map<String, dynamic> json) {
    return GDemoteRouteInput(
      cut: (json['cut'] as int),
      sketchId: json.containsKey('sketchId')
          ? Value.present(
              json['sketchId'] == null ? null : (json['sketchId'] as String))
          : Value.absent(),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
      updatedAt: json.containsKey('updatedAt')
          ? Value.present(
              json['updatedAt'] == null ? null : (json['updatedAt'] as String))
          : Value.absent(),
    );
  }

  final int cut;

  final Value<String> sketchId;

  final Value<String> basedOn;

  final Value<String> updatedAt;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$cutValue = this.cut;
    _$result['cut'] = _$cutValue;
    final _$sketchIdValue = this.sketchId;
    if (_$sketchIdValue.isPresent) {
      final _$sketchIdRequired = _$sketchIdValue.requireValue;
      _$result['sketchId'] =
          _$sketchIdRequired == null ? null : _$sketchIdRequired;
    }
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    final _$updatedAtValue = this.updatedAt;
    if (_$updatedAtValue.isPresent) {
      final _$updatedAtRequired = _$updatedAtValue.requireValue;
      _$result['updatedAt'] =
          _$updatedAtRequired == null ? null : _$updatedAtRequired;
    }
    return _$result;
  }

  GDemoteRouteInput copyWith({
    int? cut,
    Value<String>? sketchId,
    Value<String>? basedOn,
    Value<String>? updatedAt,
  }) {
    return GDemoteRouteInput(
      cut: cut ?? this.cut,
      sketchId: sketchId ?? this.sketchId,
      basedOn: basedOn ?? this.basedOn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GDemoteRouteInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GDemoteRouteInput(cut: $cut, sketchId: $sketchId, basedOn: $basedOn, updatedAt: $updatedAt)';
  }
}

class GEditRouteInput {
  const GEditRouteInput({
    required this.points,
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.mobilityType = const Value.absent(),
    required this.autoRoute,
    required this.directRoute,
    this.basedOn = const Value.absent(),
  });

  factory GEditRouteInput.fromJson(Map<String, dynamic> json) {
    return GEditRouteInput(
      points: (json['points'] as List<dynamic>)
          .map((_$e) => GLatLngInput.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      start: json.containsKey('start')
          ? Value.present(json['start'] == null
              ? null
              : GRouteAnchorInput.fromJson(
                  (json['start'] as Map<String, dynamic>)))
          : Value.absent(),
      end: json.containsKey('end')
          ? Value.present(json['end'] == null
              ? null
              : GRouteAnchorInput.fromJson(
                  (json['end'] as Map<String, dynamic>)))
          : Value.absent(),
      mobilityType: json.containsKey('mobilityType')
          ? Value.present(json['mobilityType'] == null
              ? null
              : GMobilityType.fromJson((json['mobilityType'] as String)))
          : Value.absent(),
      autoRoute: (json['autoRoute'] as bool),
      directRoute: (json['directRoute'] as bool),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
    );
  }

  final List<GLatLngInput> points;

  final Value<GRouteAnchorInput> start;

  final Value<GRouteAnchorInput> end;

  final Value<GMobilityType> mobilityType;

  final bool autoRoute;

  final bool directRoute;

  final Value<String> basedOn;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$pointsValue = this.points;
    _$result['points'] = _$pointsValue.map((_$e) => _$e.toJson()).toList();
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
    final _$mobilityTypeValue = this.mobilityType;
    if (_$mobilityTypeValue.isPresent) {
      final _$mobilityTypeRequired = _$mobilityTypeValue.requireValue;
      _$result['mobilityType'] = _$mobilityTypeRequired == null
          ? null
          : _$mobilityTypeRequired.toJson();
    }
    final _$autoRouteValue = this.autoRoute;
    _$result['autoRoute'] = _$autoRouteValue;
    final _$directRouteValue = this.directRoute;
    _$result['directRoute'] = _$directRouteValue;
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    return _$result;
  }

  GEditRouteInput copyWith({
    List<GLatLngInput>? points,
    Value<GRouteAnchorInput>? start,
    Value<GRouteAnchorInput>? end,
    Value<GMobilityType>? mobilityType,
    bool? autoRoute,
    bool? directRoute,
    Value<String>? basedOn,
  }) {
    return GEditRouteInput(
      points: points ?? this.points,
      start: start ?? this.start,
      end: end ?? this.end,
      mobilityType: mobilityType ?? this.mobilityType,
      autoRoute: autoRoute ?? this.autoRoute,
      directRoute: directRoute ?? this.directRoute,
      basedOn: basedOn ?? this.basedOn,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GEditRouteInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GEditRouteInput(points: $points, start: $start, end: $end, mobilityType: $mobilityType, autoRoute: $autoRoute, directRoute: $directRoute, basedOn: $basedOn)';
  }
}

enum GGeometrySource {
  COMPUTED,
  DRAWN,
  MATCHED,
  GPS_RECORDED,
  gUnknownEnumValue;

  static GGeometrySource fromJson(String value) {
    switch (value) {
      case r'COMPUTED':
        return GGeometrySource.COMPUTED;
      case r'DRAWN':
        return GGeometrySource.DRAWN;
      case r'MATCHED':
        return GGeometrySource.MATCHED;
      case r'GPS_RECORDED':
        return GGeometrySource.GPS_RECORDED;
      default:
        return GGeometrySource.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GGeometrySource.COMPUTED:
        return r'COMPUTED';
      case GGeometrySource.DRAWN:
        return r'DRAWN';
      case GGeometrySource.MATCHED:
        return r'MATCHED';
      case GGeometrySource.GPS_RECORDED:
        return r'GPS_RECORDED';
      case GGeometrySource.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GImageUploadRequest {
  const GImageUploadRequest({
    required this.filename,
    required this.mimeType,
    required this.size,
  });

  factory GImageUploadRequest.fromJson(Map<String, dynamic> json) {
    return GImageUploadRequest(
      filename: (json['filename'] as String),
      mimeType: (json['mimeType'] as String),
      size: (json['size'] as int),
    );
  }

  final String filename;

  final String mimeType;

  final int size;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$filenameValue = this.filename;
    _$result['filename'] = _$filenameValue;
    final _$mimeTypeValue = this.mimeType;
    _$result['mimeType'] = _$mimeTypeValue;
    final _$sizeValue = this.size;
    _$result['size'] = _$sizeValue;
    return _$result;
  }

  GImageUploadRequest copyWith({
    String? filename,
    String? mimeType,
    int? size,
  }) {
    return GImageUploadRequest(
      filename: filename ?? this.filename,
      mimeType: mimeType ?? this.mimeType,
      size: size ?? this.size,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GImageUploadRequest &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GImageUploadRequest(filename: $filename, mimeType: $mimeType, size: $size)';
  }
}

class GLatLngInput {
  const GLatLngInput({
    required this.lat,
    required this.lng,
  });

  factory GLatLngInput.fromJson(Map<String, dynamic> json) {
    return GLatLngInput(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  final double lat;

  final double lng;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$latValue = this.lat;
    _$result['lat'] = _$latValue;
    final _$lngValue = this.lng;
    _$result['lng'] = _$lngValue;
    return _$result;
  }

  GLatLngInput copyWith({
    double? lat,
    double? lng,
  }) {
    return GLatLngInput(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GLatLngInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GLatLngInput(lat: $lat, lng: $lng)';
  }
}

enum GMobilityType {
  BIKE,
  CAR,
  BOAT,
  WALK,
  TRAIN,
  BUS,
  UNKNOWN,
  gUnknownEnumValue;

  static GMobilityType fromJson(String value) {
    switch (value) {
      case r'BIKE':
        return GMobilityType.BIKE;
      case r'CAR':
        return GMobilityType.CAR;
      case r'BOAT':
        return GMobilityType.BOAT;
      case r'WALK':
        return GMobilityType.WALK;
      case r'TRAIN':
        return GMobilityType.TRAIN;
      case r'BUS':
        return GMobilityType.BUS;
      case r'UNKNOWN':
        return GMobilityType.UNKNOWN;
      default:
        return GMobilityType.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GMobilityType.BIKE:
        return r'BIKE';
      case GMobilityType.CAR:
        return r'CAR';
      case GMobilityType.BOAT:
        return r'BOAT';
      case GMobilityType.WALK:
        return r'WALK';
      case GMobilityType.TRAIN:
        return r'TRAIN';
      case GMobilityType.BUS:
        return r'BUS';
      case GMobilityType.UNKNOWN:
        return r'UNKNOWN';
      case GMobilityType.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GMoveMobilityBoundaryInput {
  const GMoveMobilityBoundaryInput({
    required this.boundaryVertex,
    required this.to,
    this.basedOn = const Value.absent(),
  });

  factory GMoveMobilityBoundaryInput.fromJson(Map<String, dynamic> json) {
    return GMoveMobilityBoundaryInput(
      boundaryVertex: (json['boundaryVertex'] as int),
      to: GSectionPointInput.fromJson((json['to'] as Map<String, dynamic>)),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
    );
  }

  final int boundaryVertex;

  final GSectionPointInput to;

  final Value<String> basedOn;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$boundaryVertexValue = this.boundaryVertex;
    _$result['boundaryVertex'] = _$boundaryVertexValue;
    final _$toValue = this.to;
    _$result['to'] = _$toValue.toJson();
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    return _$result;
  }

  GMoveMobilityBoundaryInput copyWith({
    int? boundaryVertex,
    GSectionPointInput? to,
    Value<String>? basedOn,
  }) {
    return GMoveMobilityBoundaryInput(
      boundaryVertex: boundaryVertex ?? this.boundaryVertex,
      to: to ?? this.to,
      basedOn: basedOn ?? this.basedOn,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GMoveMobilityBoundaryInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GMoveMobilityBoundaryInput(boundaryVertex: $boundaryVertex, to: $to, basedOn: $basedOn)';
  }
}

class GPromoteSketchInput {
  const GPromoteSketchInput({
    required this.sketchId,
    required this.edgeId,
    required this.upTo,
    this.basedOn = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });

  factory GPromoteSketchInput.fromJson(Map<String, dynamic> json) {
    return GPromoteSketchInput(
      sketchId: (json['sketchId'] as String),
      edgeId: (json['edgeId'] as String),
      upTo: (json['upTo'] as int),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
      updatedAt: json.containsKey('updatedAt')
          ? Value.present(
              json['updatedAt'] == null ? null : (json['updatedAt'] as String))
          : Value.absent(),
    );
  }

  final String sketchId;

  final String edgeId;

  final int upTo;

  final Value<String> basedOn;

  final Value<String> updatedAt;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$sketchIdValue = this.sketchId;
    _$result['sketchId'] = _$sketchIdValue;
    final _$edgeIdValue = this.edgeId;
    _$result['edgeId'] = _$edgeIdValue;
    final _$upToValue = this.upTo;
    _$result['upTo'] = _$upToValue;
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    final _$updatedAtValue = this.updatedAt;
    if (_$updatedAtValue.isPresent) {
      final _$updatedAtRequired = _$updatedAtValue.requireValue;
      _$result['updatedAt'] =
          _$updatedAtRequired == null ? null : _$updatedAtRequired;
    }
    return _$result;
  }

  GPromoteSketchInput copyWith({
    String? sketchId,
    String? edgeId,
    int? upTo,
    Value<String>? basedOn,
    Value<String>? updatedAt,
  }) {
    return GPromoteSketchInput(
      sketchId: sketchId ?? this.sketchId,
      edgeId: edgeId ?? this.edgeId,
      upTo: upTo ?? this.upTo,
      basedOn: basedOn ?? this.basedOn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GPromoteSketchInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GPromoteSketchInput(sketchId: $sketchId, edgeId: $edgeId, upTo: $upTo, basedOn: $basedOn, updatedAt: $updatedAt)';
  }
}

class GRangeMobilityInput {
  const GRangeMobilityInput({
    required this.start,
    required this.end,
    required this.mobilityType,
    this.basedOn = const Value.absent(),
  });

  factory GRangeMobilityInput.fromJson(Map<String, dynamic> json) {
    return GRangeMobilityInput(
      start:
          GSectionPointInput.fromJson((json['start'] as Map<String, dynamic>)),
      end: GSectionPointInput.fromJson((json['end'] as Map<String, dynamic>)),
      mobilityType: GMobilityType.fromJson((json['mobilityType'] as String)),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
    );
  }

  final GSectionPointInput start;

  final GSectionPointInput end;

  final GMobilityType mobilityType;

  final Value<String> basedOn;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$startValue = this.start;
    _$result['start'] = _$startValue.toJson();
    final _$endValue = this.end;
    _$result['end'] = _$endValue.toJson();
    final _$mobilityTypeValue = this.mobilityType;
    _$result['mobilityType'] = _$mobilityTypeValue.toJson();
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    return _$result;
  }

  GRangeMobilityInput copyWith({
    GSectionPointInput? start,
    GSectionPointInput? end,
    GMobilityType? mobilityType,
    Value<String>? basedOn,
  }) {
    return GRangeMobilityInput(
      start: start ?? this.start,
      end: end ?? this.end,
      mobilityType: mobilityType ?? this.mobilityType,
      basedOn: basedOn ?? this.basedOn,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRangeMobilityInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRangeMobilityInput(start: $start, end: $end, mobilityType: $mobilityType, basedOn: $basedOn)';
  }
}

enum GRefinementFailure {
  ROUTER_UNAVAILABLE,
  NO_ROUTE_FOUND,
  EMPTY_ROUTE,
  gUnknownEnumValue;

  static GRefinementFailure fromJson(String value) {
    switch (value) {
      case r'ROUTER_UNAVAILABLE':
        return GRefinementFailure.ROUTER_UNAVAILABLE;
      case r'NO_ROUTE_FOUND':
        return GRefinementFailure.NO_ROUTE_FOUND;
      case r'EMPTY_ROUTE':
        return GRefinementFailure.EMPTY_ROUTE;
      default:
        return GRefinementFailure.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GRefinementFailure.ROUTER_UNAVAILABLE:
        return r'ROUTER_UNAVAILABLE';
      case GRefinementFailure.NO_ROUTE_FOUND:
        return r'NO_ROUTE_FOUND';
      case GRefinementFailure.EMPTY_ROUTE:
        return r'EMPTY_ROUTE';
      case GRefinementFailure.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GReorderContentInput {
  const GReorderContentInput({
    required this.container,
    required this.blockIds,
  });

  factory GReorderContentInput.fromJson(Map<String, dynamic> json) {
    return GReorderContentInput(
      container: GContentContainerInput.fromJson(
          (json['container'] as Map<String, dynamic>)),
      blockIds: (json['blockIds'] as List<dynamic>)
          .map((_$e) => (_$e as String))
          .toList(),
    );
  }

  final GContentContainerInput container;

  final List<String> blockIds;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$containerValue = this.container;
    _$result['container'] = _$containerValue.toJson();
    final _$blockIdsValue = this.blockIds;
    _$result['blockIds'] = _$blockIdsValue.map((_$e) => _$e).toList();
    return _$result;
  }

  GReorderContentInput copyWith({
    GContentContainerInput? container,
    List<String>? blockIds,
  }) {
    return GReorderContentInput(
      container: container ?? this.container,
      blockIds: blockIds ?? this.blockIds,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GReorderContentInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GReorderContentInput(container: $container, blockIds: $blockIds)';
  }
}

enum GResultMode {
  PLACE,
  CATEGORY,
  gUnknownEnumValue;

  static GResultMode fromJson(String value) {
    switch (value) {
      case r'PLACE':
        return GResultMode.PLACE;
      case r'CATEGORY':
        return GResultMode.CATEGORY;
      default:
        return GResultMode.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GResultMode.PLACE:
        return r'PLACE';
      case GResultMode.CATEGORY:
        return r'CATEGORY';
      case GResultMode.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GRouteAnchorInput {
  const GRouteAnchorInput({
    this.section = const Value.absent(),
    this.endpoint = const Value.absent(),
  });

  factory GRouteAnchorInput.fromJson(Map<String, dynamic> json) {
    return GRouteAnchorInput(
      section: json.containsKey('section')
          ? Value.present(json['section'] == null
              ? null
              : GSectionAnchorInput.fromJson(
                  (json['section'] as Map<String, dynamic>)))
          : Value.absent(),
      endpoint: json.containsKey('endpoint')
          ? Value.present(json['endpoint'] == null
              ? null
              : GRouteEndpoint.fromJson((json['endpoint'] as String)))
          : Value.absent(),
    );
  }

  final Value<GSectionAnchorInput> section;

  final Value<GRouteEndpoint> endpoint;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$sectionValue = this.section;
    if (_$sectionValue.isPresent) {
      final _$sectionRequired = _$sectionValue.requireValue;
      _$result['section'] =
          _$sectionRequired == null ? null : _$sectionRequired.toJson();
    }
    final _$endpointValue = this.endpoint;
    if (_$endpointValue.isPresent) {
      final _$endpointRequired = _$endpointValue.requireValue;
      _$result['endpoint'] =
          _$endpointRequired == null ? null : _$endpointRequired.toJson();
    }
    return _$result;
  }

  GRouteAnchorInput copyWith({
    Value<GSectionAnchorInput>? section,
    Value<GRouteEndpoint>? endpoint,
  }) {
    return GRouteAnchorInput(
      section: section ?? this.section,
      endpoint: endpoint ?? this.endpoint,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteAnchorInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteAnchorInput(section: $section, endpoint: $endpoint)';
  }
}

enum GRouteEditErrorCode {
  PROPOSAL_EXPIRED,
  STALE_ROUTE,
  INVALID_ANCHOR,
  INVALID_EDIT,
  TRIP_NOT_FOUND,
  gUnknownEnumValue;

  static GRouteEditErrorCode fromJson(String value) {
    switch (value) {
      case r'PROPOSAL_EXPIRED':
        return GRouteEditErrorCode.PROPOSAL_EXPIRED;
      case r'STALE_ROUTE':
        return GRouteEditErrorCode.STALE_ROUTE;
      case r'INVALID_ANCHOR':
        return GRouteEditErrorCode.INVALID_ANCHOR;
      case r'INVALID_EDIT':
        return GRouteEditErrorCode.INVALID_EDIT;
      case r'TRIP_NOT_FOUND':
        return GRouteEditErrorCode.TRIP_NOT_FOUND;
      default:
        return GRouteEditErrorCode.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GRouteEditErrorCode.PROPOSAL_EXPIRED:
        return r'PROPOSAL_EXPIRED';
      case GRouteEditErrorCode.STALE_ROUTE:
        return r'STALE_ROUTE';
      case GRouteEditErrorCode.INVALID_ANCHOR:
        return r'INVALID_ANCHOR';
      case GRouteEditErrorCode.INVALID_EDIT:
        return r'INVALID_EDIT';
      case GRouteEditErrorCode.TRIP_NOT_FOUND:
        return r'TRIP_NOT_FOUND';
      case GRouteEditErrorCode.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

enum GRouteEndpoint {
  ROUTE_START,
  ROUTE_END,
  gUnknownEnumValue;

  static GRouteEndpoint fromJson(String value) {
    switch (value) {
      case r'ROUTE_START':
        return GRouteEndpoint.ROUTE_START;
      case r'ROUTE_END':
        return GRouteEndpoint.ROUTE_END;
      default:
        return GRouteEndpoint.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GRouteEndpoint.ROUTE_START:
        return r'ROUTE_START';
      case GRouteEndpoint.ROUTE_END:
        return r'ROUTE_END';
      case GRouteEndpoint.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GMoveRouteInput {
  const GMoveRouteInput({
    required this.lat,
    required this.lng,
    this.basedOn = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });

  factory GMoveRouteInput.fromJson(Map<String, dynamic> json) {
    return GMoveRouteInput(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
      updatedAt: json.containsKey('updatedAt')
          ? Value.present(
              json['updatedAt'] == null ? null : (json['updatedAt'] as String))
          : Value.absent(),
    );
  }

  final double lat;

  final double lng;

  final Value<String> basedOn;

  final Value<String> updatedAt;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$latValue = this.lat;
    _$result['lat'] = _$latValue;
    final _$lngValue = this.lng;
    _$result['lng'] = _$lngValue;
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    final _$updatedAtValue = this.updatedAt;
    if (_$updatedAtValue.isPresent) {
      final _$updatedAtRequired = _$updatedAtValue.requireValue;
      _$result['updatedAt'] =
          _$updatedAtRequired == null ? null : _$updatedAtRequired;
    }
    return _$result;
  }

  GMoveRouteInput copyWith({
    double? lat,
    double? lng,
    Value<String>? basedOn,
    Value<String>? updatedAt,
  }) {
    return GMoveRouteInput(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      basedOn: basedOn ?? this.basedOn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GMoveRouteInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GMoveRouteInput(lat: $lat, lng: $lng, basedOn: $basedOn, updatedAt: $updatedAt)';
  }
}

class GRouteCompositionInput {
  const GRouteCompositionInput({
    required this.id,
    this.title = const Value.absent(),
    required this.updatedAt,
    required this.pieces,
  });

  factory GRouteCompositionInput.fromJson(Map<String, dynamic> json) {
    return GRouteCompositionInput(
      id: (json['id'] as String),
      title: json.containsKey('title')
          ? Value.present(
              json['title'] == null ? null : (json['title'] as String))
          : Value.absent(),
      updatedAt: (json['updatedAt'] as String),
      pieces: (json['pieces'] as Object),
    );
  }

  final String id;

  final Value<String> title;

  final String updatedAt;

  final Object pieces;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    final _$titleValue = this.title;
    if (_$titleValue.isPresent) {
      final _$titleRequired = _$titleValue.requireValue;
      _$result['title'] = _$titleRequired == null ? null : _$titleRequired;
    }
    final _$updatedAtValue = this.updatedAt;
    _$result['updatedAt'] = _$updatedAtValue;
    final _$piecesValue = this.pieces;
    _$result['pieces'] = _$piecesValue;
    return _$result;
  }

  GRouteCompositionInput copyWith({
    String? id,
    Value<String>? title,
    String? updatedAt,
    Object? pieces,
  }) {
    return GRouteCompositionInput(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      pieces: pieces ?? this.pieces,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteCompositionInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteCompositionInput(id: $id, title: $title, updatedAt: $updatedAt, pieces: $pieces)';
  }
}

class GRouteSketchInput {
  const GRouteSketchInput({
    required this.id,
    this.title = const Value.absent(),
    required this.updatedAt,
    required this.nodes,
    required this.edges,
  });

  factory GRouteSketchInput.fromJson(Map<String, dynamic> json) {
    return GRouteSketchInput(
      id: (json['id'] as String),
      title: json.containsKey('title')
          ? Value.present(
              json['title'] == null ? null : (json['title'] as String))
          : Value.absent(),
      updatedAt: (json['updatedAt'] as String),
      nodes: (json['nodes'] as Object),
      edges: (json['edges'] as Object),
    );
  }

  final String id;

  final Value<String> title;

  final String updatedAt;

  final Object nodes;

  final Object edges;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$idValue = this.id;
    _$result['id'] = _$idValue;
    final _$titleValue = this.title;
    if (_$titleValue.isPresent) {
      final _$titleRequired = _$titleValue.requireValue;
      _$result['title'] = _$titleRequired == null ? null : _$titleRequired;
    }
    final _$updatedAtValue = this.updatedAt;
    _$result['updatedAt'] = _$updatedAtValue;
    final _$nodesValue = this.nodes;
    _$result['nodes'] = _$nodesValue;
    final _$edgesValue = this.edges;
    _$result['edges'] = _$edgesValue;
    return _$result;
  }

  GRouteSketchInput copyWith({
    String? id,
    Value<String>? title,
    String? updatedAt,
    Object? nodes,
    Object? edges,
  }) {
    return GRouteSketchInput(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      nodes: nodes ?? this.nodes,
      edges: edges ?? this.edges,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GRouteSketchInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GRouteSketchInput(id: $id, title: $title, updatedAt: $updatedAt, nodes: $nodes, edges: $edges)';
  }
}

enum GSearchMode {
  AUTO,
  PLACE,
  CATEGORY,
  gUnknownEnumValue;

  static GSearchMode fromJson(String value) {
    switch (value) {
      case r'AUTO':
        return GSearchMode.AUTO;
      case r'PLACE':
        return GSearchMode.PLACE;
      case r'CATEGORY':
        return GSearchMode.CATEGORY;
      default:
        return GSearchMode.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GSearchMode.AUTO:
        return r'AUTO';
      case GSearchMode.PLACE:
        return r'PLACE';
      case GSearchMode.CATEGORY:
        return r'CATEGORY';
      case GSearchMode.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GSectionAnchorInput {
  const GSectionAnchorInput({
    required this.sectionId,
    required this.point,
  });

  factory GSectionAnchorInput.fromJson(Map<String, dynamic> json) {
    return GSectionAnchorInput(
      sectionId: (json['sectionId'] as String),
      point: GLatLngInput.fromJson((json['point'] as Map<String, dynamic>)),
    );
  }

  final String sectionId;

  final GLatLngInput point;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$sectionIdValue = this.sectionId;
    _$result['sectionId'] = _$sectionIdValue;
    final _$pointValue = this.point;
    _$result['point'] = _$pointValue.toJson();
    return _$result;
  }

  GSectionAnchorInput copyWith({
    String? sectionId,
    GLatLngInput? point,
  }) {
    return GSectionAnchorInput(
      sectionId: sectionId ?? this.sectionId,
      point: point ?? this.point,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSectionAnchorInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSectionAnchorInput(sectionId: $sectionId, point: $point)';
  }
}

class GSectionPointInput {
  const GSectionPointInput({
    required this.sectionId,
    required this.point,
  });

  factory GSectionPointInput.fromJson(Map<String, dynamic> json) {
    return GSectionPointInput(
      sectionId: (json['sectionId'] as String),
      point: GLatLngInput.fromJson((json['point'] as Map<String, dynamic>)),
    );
  }

  final String sectionId;

  final GLatLngInput point;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$sectionIdValue = this.sectionId;
    _$result['sectionId'] = _$sectionIdValue;
    final _$pointValue = this.point;
    _$result['point'] = _$pointValue.toJson();
    return _$result;
  }

  GSectionPointInput copyWith({
    String? sectionId,
    GLatLngInput? point,
  }) {
    return GSectionPointInput(
      sectionId: sectionId ?? this.sectionId,
      point: point ?? this.point,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GSectionPointInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GSectionPointInput(sectionId: $sectionId, point: $point)';
  }
}

enum GTerritoryLevel {
  WORLD,
  CONTINENT,
  COUNTRY,
  REGION,
  SUBREGION,
  LOCALITY,
  gUnknownEnumValue;

  static GTerritoryLevel fromJson(String value) {
    switch (value) {
      case r'WORLD':
        return GTerritoryLevel.WORLD;
      case r'CONTINENT':
        return GTerritoryLevel.CONTINENT;
      case r'COUNTRY':
        return GTerritoryLevel.COUNTRY;
      case r'REGION':
        return GTerritoryLevel.REGION;
      case r'SUBREGION':
        return GTerritoryLevel.SUBREGION;
      case r'LOCALITY':
        return GTerritoryLevel.LOCALITY;
      default:
        return GTerritoryLevel.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GTerritoryLevel.WORLD:
        return r'WORLD';
      case GTerritoryLevel.CONTINENT:
        return r'CONTINENT';
      case GTerritoryLevel.COUNTRY:
        return r'COUNTRY';
      case GTerritoryLevel.REGION:
        return r'REGION';
      case GTerritoryLevel.SUBREGION:
        return r'SUBREGION';
      case GTerritoryLevel.LOCALITY:
        return r'LOCALITY';
      case GTerritoryLevel.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GTileInput {
  const GTileInput({
    required this.z,
    required this.x,
    required this.y,
  });

  factory GTileInput.fromJson(Map<String, dynamic> json) {
    return GTileInput(
      z: (json['z'] as int),
      x: (json['x'] as int),
      y: (json['y'] as int),
    );
  }

  final int z;

  final int x;

  final int y;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$zValue = this.z;
    _$result['z'] = _$zValue;
    final _$xValue = this.x;
    _$result['x'] = _$xValue;
    final _$yValue = this.y;
    _$result['y'] = _$yValue;
    return _$result;
  }

  GTileInput copyWith({
    int? z,
    int? x,
    int? y,
  }) {
    return GTileInput(
      z: z ?? this.z,
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTileInput && _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTileInput(z: $z, x: $x, y: $y)';
  }
}

class GTrimRouteInput {
  const GTrimRouteInput({
    required this.end,
    required this.lengthM,
    this.basedOn = const Value.absent(),
  });

  factory GTrimRouteInput.fromJson(Map<String, dynamic> json) {
    return GTrimRouteInput(
      end: GRouteEndpoint.fromJson((json['end'] as String)),
      lengthM: (json['lengthM'] as num).toDouble(),
      basedOn: json.containsKey('basedOn')
          ? Value.present(
              json['basedOn'] == null ? null : (json['basedOn'] as String))
          : Value.absent(),
    );
  }

  final GRouteEndpoint end;

  final double lengthM;

  final Value<String> basedOn;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$endValue = this.end;
    _$result['end'] = _$endValue.toJson();
    final _$lengthMValue = this.lengthM;
    _$result['lengthM'] = _$lengthMValue;
    final _$basedOnValue = this.basedOn;
    if (_$basedOnValue.isPresent) {
      final _$basedOnRequired = _$basedOnValue.requireValue;
      _$result['basedOn'] =
          _$basedOnRequired == null ? null : _$basedOnRequired;
    }
    return _$result;
  }

  GTrimRouteInput copyWith({
    GRouteEndpoint? end,
    double? lengthM,
    Value<String>? basedOn,
  }) {
    return GTrimRouteInput(
      end: end ?? this.end,
      lengthM: lengthM ?? this.lengthM,
      basedOn: basedOn ?? this.basedOn,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTrimRouteInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTrimRouteInput(end: $end, lengthM: $lengthM, basedOn: $basedOn)';
  }
}

class GTripDiscoveryFilters {
  const GTripDiscoveryFilters({
    this.minDays = const Value.absent(),
    this.maxDays = const Value.absent(),
    this.mobilities = const Value.absent(),
    this.minLengthKm = const Value.absent(),
    this.maxLengthKm = const Value.absent(),
  });

  factory GTripDiscoveryFilters.fromJson(Map<String, dynamic> json) {
    return GTripDiscoveryFilters(
      minDays: json.containsKey('minDays')
          ? Value.present(
              json['minDays'] == null ? null : (json['minDays'] as int))
          : Value.absent(),
      maxDays: json.containsKey('maxDays')
          ? Value.present(
              json['maxDays'] == null ? null : (json['maxDays'] as int))
          : Value.absent(),
      mobilities: json.containsKey('mobilities')
          ? Value.present(json['mobilities'] == null
              ? null
              : (json['mobilities'] as List<dynamic>)
                  .map((_$e) => GMobilityType.fromJson((_$e as String)))
                  .toList())
          : Value.absent(),
      minLengthKm: json.containsKey('minLengthKm')
          ? Value.present(json['minLengthKm'] == null
              ? null
              : (json['minLengthKm'] as num).toDouble())
          : Value.absent(),
      maxLengthKm: json.containsKey('maxLengthKm')
          ? Value.present(json['maxLengthKm'] == null
              ? null
              : (json['maxLengthKm'] as num).toDouble())
          : Value.absent(),
    );
  }

  final Value<int> minDays;

  final Value<int> maxDays;

  final Value<List<GMobilityType>> mobilities;

  final Value<double> minLengthKm;

  final Value<double> maxLengthKm;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$minDaysValue = this.minDays;
    if (_$minDaysValue.isPresent) {
      final _$minDaysRequired = _$minDaysValue.requireValue;
      _$result['minDays'] =
          _$minDaysRequired == null ? null : _$minDaysRequired;
    }
    final _$maxDaysValue = this.maxDays;
    if (_$maxDaysValue.isPresent) {
      final _$maxDaysRequired = _$maxDaysValue.requireValue;
      _$result['maxDays'] =
          _$maxDaysRequired == null ? null : _$maxDaysRequired;
    }
    final _$mobilitiesValue = this.mobilities;
    if (_$mobilitiesValue.isPresent) {
      final _$mobilitiesRequired = _$mobilitiesValue.requireValue;
      _$result['mobilities'] = _$mobilitiesRequired == null
          ? null
          : _$mobilitiesRequired.map((_$e) => _$e.toJson()).toList();
    }
    final _$minLengthKmValue = this.minLengthKm;
    if (_$minLengthKmValue.isPresent) {
      final _$minLengthKmRequired = _$minLengthKmValue.requireValue;
      _$result['minLengthKm'] =
          _$minLengthKmRequired == null ? null : _$minLengthKmRequired;
    }
    final _$maxLengthKmValue = this.maxLengthKm;
    if (_$maxLengthKmValue.isPresent) {
      final _$maxLengthKmRequired = _$maxLengthKmValue.requireValue;
      _$result['maxLengthKm'] =
          _$maxLengthKmRequired == null ? null : _$maxLengthKmRequired;
    }
    return _$result;
  }

  GTripDiscoveryFilters copyWith({
    Value<int>? minDays,
    Value<int>? maxDays,
    Value<List<GMobilityType>>? mobilities,
    Value<double>? minLengthKm,
    Value<double>? maxLengthKm,
  }) {
    return GTripDiscoveryFilters(
      minDays: minDays ?? this.minDays,
      maxDays: maxDays ?? this.maxDays,
      mobilities: mobilities ?? this.mobilities,
      minLengthKm: minLengthKm ?? this.minLengthKm,
      maxLengthKm: maxLengthKm ?? this.maxLengthKm,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripDiscoveryFilters &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTripDiscoveryFilters(minDays: $minDays, maxDays: $maxDays, mobilities: $mobilities, minLengthKm: $minLengthKm, maxLengthKm: $maxLengthKm)';
  }
}

enum GTripStatus {
  PLANNED,
  ONGOING,
  FINISHED,
  gUnknownEnumValue;

  static GTripStatus fromJson(String value) {
    switch (value) {
      case r'PLANNED':
        return GTripStatus.PLANNED;
      case r'ONGOING':
        return GTripStatus.ONGOING;
      case r'FINISHED':
        return GTripStatus.FINISHED;
      default:
        return GTripStatus.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GTripStatus.PLANNED:
        return r'PLANNED';
      case GTripStatus.ONGOING:
        return r'ONGOING';
      case GTripStatus.FINISHED:
        return r'FINISHED';
      case GTripStatus.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GTripUpdateInput {
  const GTripUpdateInput({
    this.title = const Value.absent(),
    this.status = const Value.absent(),
    this.date = const Value.absent(),
    this.origin = const Value.absent(),
  });

  factory GTripUpdateInput.fromJson(Map<String, dynamic> json) {
    return GTripUpdateInput(
      title: json.containsKey('title')
          ? Value.present(
              json['title'] == null ? null : (json['title'] as String))
          : Value.absent(),
      status: json.containsKey('status')
          ? Value.present(json['status'] == null
              ? null
              : GTripStatus.fromJson((json['status'] as String)))
          : Value.absent(),
      date: json.containsKey('date')
          ? Value.present(
              json['date'] == null ? null : (json['date'] as String))
          : Value.absent(),
      origin: json.containsKey('origin')
          ? Value.present(json['origin'] == null
              ? null
              : GLatLngInput.fromJson((json['origin'] as Map<String, dynamic>)))
          : Value.absent(),
    );
  }

  final Value<String> title;

  final Value<GTripStatus> status;

  final Value<String> date;

  final Value<GLatLngInput> origin;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$titleValue = this.title;
    if (_$titleValue.isPresent) {
      final _$titleRequired = _$titleValue.requireValue;
      _$result['title'] = _$titleRequired == null ? null : _$titleRequired;
    }
    final _$statusValue = this.status;
    if (_$statusValue.isPresent) {
      final _$statusRequired = _$statusValue.requireValue;
      _$result['status'] =
          _$statusRequired == null ? null : _$statusRequired.toJson();
    }
    final _$dateValue = this.date;
    if (_$dateValue.isPresent) {
      final _$dateRequired = _$dateValue.requireValue;
      _$result['date'] = _$dateRequired == null ? null : _$dateRequired;
    }
    final _$originValue = this.origin;
    if (_$originValue.isPresent) {
      final _$originRequired = _$originValue.requireValue;
      _$result['origin'] =
          _$originRequired == null ? null : _$originRequired.toJson();
    }
    return _$result;
  }

  GTripUpdateInput copyWith({
    Value<String>? title,
    Value<GTripStatus>? status,
    Value<String>? date,
    Value<GLatLngInput>? origin,
  }) {
    return GTripUpdateInput(
      title: title ?? this.title,
      status: status ?? this.status,
      date: date ?? this.date,
      origin: origin ?? this.origin,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripUpdateInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GTripUpdateInput(title: $title, status: $status, date: $date, origin: $origin)';
  }
}

class GUpdateUserProfileInput {
  const GUpdateUserProfileInput({
    this.profilePicture = const Value.absent(),
    this.bio = const Value.absent(),
  });

  factory GUpdateUserProfileInput.fromJson(Map<String, dynamic> json) {
    return GUpdateUserProfileInput(
      profilePicture: json.containsKey('profilePicture')
          ? Value.present(json['profilePicture'] == null
              ? null
              : (json['profilePicture'] as String))
          : Value.absent(),
      bio: json.containsKey('bio')
          ? Value.present(json['bio'] == null ? null : (json['bio'] as String))
          : Value.absent(),
    );
  }

  final Value<String> profilePicture;

  final Value<String> bio;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$profilePictureValue = this.profilePicture;
    if (_$profilePictureValue.isPresent) {
      final _$profilePictureRequired = _$profilePictureValue.requireValue;
      _$result['profilePicture'] =
          _$profilePictureRequired == null ? null : _$profilePictureRequired;
    }
    final _$bioValue = this.bio;
    if (_$bioValue.isPresent) {
      final _$bioRequired = _$bioValue.requireValue;
      _$result['bio'] = _$bioRequired == null ? null : _$bioRequired;
    }
    return _$result;
  }

  GUpdateUserProfileInput copyWith({
    Value<String>? profilePicture,
    Value<String>? bio,
  }) {
    return GUpdateUserProfileInput(
      profilePicture: profilePicture ?? this.profilePicture,
      bio: bio ?? this.bio,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GUpdateUserProfileInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GUpdateUserProfileInput(profilePicture: $profilePicture, bio: $bio)';
  }
}

enum GWaypointKind {
  EAT,
  RESUPPLY,
  REPAIR,
  SIGHTSEE,
  gUnknownEnumValue;

  static GWaypointKind fromJson(String value) {
    switch (value) {
      case r'EAT':
        return GWaypointKind.EAT;
      case r'RESUPPLY':
        return GWaypointKind.RESUPPLY;
      case r'REPAIR':
        return GWaypointKind.REPAIR;
      case r'SIGHTSEE':
        return GWaypointKind.SIGHTSEE;
      default:
        return GWaypointKind.gUnknownEnumValue;
    }
  }

  String toJson() {
    switch (this) {
      case GWaypointKind.EAT:
        return r'EAT';
      case GWaypointKind.RESUPPLY:
        return r'RESUPPLY';
      case GWaypointKind.REPAIR:
        return r'REPAIR';
      case GWaypointKind.SIGHTSEE:
        return r'SIGHTSEE';
      case GWaypointKind.gUnknownEnumValue:
        return r'gUnknownEnumValue';
    }
  }
}

class GWaypointUpdateInput {
  const GWaypointUpdateInput({
    this.anchorPosition = const Value.absent(),
    this.location = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.vertexId = const Value.absent(),
  });

  factory GWaypointUpdateInput.fromJson(Map<String, dynamic> json) {
    return GWaypointUpdateInput(
      anchorPosition: json.containsKey('anchorPosition')
          ? Value.present(json['anchorPosition'] == null
              ? null
              : (json['anchorPosition'] as num).toDouble())
          : Value.absent(),
      location: json.containsKey('location')
          ? Value.present(json['location'] == null
              ? null
              : GLatLngInput.fromJson(
                  (json['location'] as Map<String, dynamic>)))
          : Value.absent(),
      title: json.containsKey('title')
          ? Value.present(
              json['title'] == null ? null : (json['title'] as String))
          : Value.absent(),
      kind: json.containsKey('kind')
          ? Value.present(json['kind'] == null
              ? null
              : GWaypointKind.fromJson((json['kind'] as String)))
          : Value.absent(),
      vertexId: json.containsKey('vertexId')
          ? Value.present(
              json['vertexId'] == null ? null : (json['vertexId'] as int))
          : Value.absent(),
    );
  }

  final Value<double> anchorPosition;

  final Value<GLatLngInput> location;

  final Value<String> title;

  final Value<GWaypointKind> kind;

  final Value<int> vertexId;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    final _$anchorPositionValue = this.anchorPosition;
    if (_$anchorPositionValue.isPresent) {
      final _$anchorPositionRequired = _$anchorPositionValue.requireValue;
      _$result['anchorPosition'] =
          _$anchorPositionRequired == null ? null : _$anchorPositionRequired;
    }
    final _$locationValue = this.location;
    if (_$locationValue.isPresent) {
      final _$locationRequired = _$locationValue.requireValue;
      _$result['location'] =
          _$locationRequired == null ? null : _$locationRequired.toJson();
    }
    final _$titleValue = this.title;
    if (_$titleValue.isPresent) {
      final _$titleRequired = _$titleValue.requireValue;
      _$result['title'] = _$titleRequired == null ? null : _$titleRequired;
    }
    final _$kindValue = this.kind;
    if (_$kindValue.isPresent) {
      final _$kindRequired = _$kindValue.requireValue;
      _$result['kind'] =
          _$kindRequired == null ? null : _$kindRequired.toJson();
    }
    final _$vertexIdValue = this.vertexId;
    if (_$vertexIdValue.isPresent) {
      final _$vertexIdRequired = _$vertexIdValue.requireValue;
      _$result['vertexId'] =
          _$vertexIdRequired == null ? null : _$vertexIdRequired;
    }
    return _$result;
  }

  GWaypointUpdateInput copyWith({
    Value<double>? anchorPosition,
    Value<GLatLngInput>? location,
    Value<String>? title,
    Value<GWaypointKind>? kind,
    Value<int>? vertexId,
  }) {
    return GWaypointUpdateInput(
      anchorPosition: anchorPosition ?? this.anchorPosition,
      location: location ?? this.location,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      vertexId: vertexId ?? this.vertexId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GWaypointUpdateInput &&
            _gqlUtils.deepEquals(toJson(), other.toJson()));
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, _gqlUtils.deepHash(toJson()));
  }

  @override
  String toString() {
    return 'GWaypointUpdateInput(anchorPosition: $anchorPosition, location: $location, title: $title, kind: $kind, vertexId: $vertexId)';
  }
}

const Map<String, Set<String>> possibleTypesMap = {
  'CreateProfileResult': {
    'CreateProfileSuccess',
    'CreateProfileError',
  },
  'EditRoutePayload': {
    'EditRouteSuccess',
    'EditRouteError',
  },
  'RoutePreviewPayload': {
    'RoutePreviewSuccess',
    'EditRouteError',
  },
};
