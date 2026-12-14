// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/geo_fields.data.gql.dart'
    as _i4;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_fields.data.gql.dart'
    as _i7;
import 'package:vamos_cartographie/domain_features/route/data/graphql/__generated__/route_fields.data.gql.dart'
    as _i5;
import 'package:vamos_cartographie/domain_features/stored_file/data/graphql/__generated__/file_storage_fields.data.gql.dart'
    as _i2;
import 'package:vamos_cartographie/domain_features/user_profile/data/graphql/__generated__/user_profile_fields.data.gql.dart'
    as _i3;
import 'package:vamos_cartographie/domain_features/waypoint/data/graphql/__generated__/waypoint_fields.data.gql.dart'
    as _i6;

abstract class GTripSummary {
  String get id;
  String get title;
  String? get date;
  _i1.GTripStatus? get status;
  String get description;
  _i2.GStoredFile? get coverImage;
  _i2.GStoredFile? get snapshot;
  int get imageCount;
  _i3.GUserProfileDetails get owner;
  String get G__typename;
}

class GTripSummaryData implements GTripSummary {
  const GTripSummaryData({
    required this.id,
    required this.title,
    this.date,
    this.status,
    required this.description,
    this.coverImage,
    this.snapshot,
    required this.imageCount,
    required this.owner,
    this.G__typename = 'TripType',
  });

  factory GTripSummaryData.fromJson(Map<String, dynamic> json) {
    return GTripSummaryData(
      id: (json['id'] as String),
      title: (json['title'] as String),
      date: json['date'] == null ? null : (json['date'] as String),
      status: json['status'] == null
          ? null
          : _i1.GTripStatus.fromJson((json['status'] as String)),
      description: (json['description'] as String),
      coverImage: json['coverImage'] == null
          ? null
          : _i2.GStoredFileData.fromJson(
              (json['coverImage'] as Map<String, dynamic>)),
      snapshot: json['snapshot'] == null
          ? null
          : _i2.GStoredFileData.fromJson(
              (json['snapshot'] as Map<String, dynamic>)),
      imageCount: (json['imageCount'] as int),
      owner: _i3.GUserProfileDetailsData.fromJson(
          (json['owner'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
    );
  }

  final String id;

  final String title;

  final String? date;

  final _i1.GTripStatus? status;

  final String description;

  final _i2.GStoredFileData? coverImage;

  final _i2.GStoredFileData? snapshot;

  final int imageCount;

  final _i3.GUserProfileDetailsData owner;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['title'] = this.title;
    final _$dateValue = this.date;
    _$result['date'] = _$dateValue == null ? null : _$dateValue;
    final _$statusValue = this.status;
    _$result['status'] = _$statusValue == null ? null : _$statusValue.toJson();
    _$result['description'] = this.description;
    final _$coverImageValue = this.coverImage;
    _$result['coverImage'] =
        _$coverImageValue == null ? null : _$coverImageValue.toJson();
    final _$snapshotValue = this.snapshot;
    _$result['snapshot'] =
        _$snapshotValue == null ? null : _$snapshotValue.toJson();
    _$result['imageCount'] = this.imageCount;
    _$result['owner'] = this.owner.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripSummaryData copyWith({
    String? id,
    String? title,
    String? date,
    bool dateIsSet = false,
    _i1.GTripStatus? status,
    bool statusIsSet = false,
    String? description,
    _i2.GStoredFileData? coverImage,
    bool coverImageIsSet = false,
    _i2.GStoredFileData? snapshot,
    bool snapshotIsSet = false,
    int? imageCount,
    _i3.GUserProfileDetailsData? owner,
    String? G__typename,
  }) {
    return GTripSummaryData(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date != null || dateIsSet ? date : this.date,
      status: status != null || statusIsSet ? status : this.status,
      description: description ?? this.description,
      coverImage:
          coverImage != null || coverImageIsSet ? coverImage : this.coverImage,
      snapshot: snapshot != null || snapshotIsSet ? snapshot : this.snapshot,
      imageCount: imageCount ?? this.imageCount,
      owner: owner ?? this.owner,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripSummaryData &&
            id == other.id &&
            title == other.title &&
            date == other.date &&
            status == other.status &&
            description == other.description &&
            coverImage == other.coverImage &&
            snapshot == other.snapshot &&
            imageCount == other.imageCount &&
            owner == other.owner &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, id, title, date, status, description,
        coverImage, snapshot, imageCount, owner, G__typename);
  }

  @override
  String toString() {
    return 'GTripSummaryData(id: $id, title: $title, date: $date, status: $status, description: $description, coverImage: $coverImage, snapshot: $snapshot, imageCount: $imageCount, owner: $owner, G__typename: $G__typename)';
  }
}

abstract class GTripFull {
  String get id;
  String get title;
  String? get date;
  _i1.GTripStatus? get status;
  String get description;
  _i2.GStoredFile? get coverImage;
  _i2.GStoredFile? get snapshot;
  int get imageCount;
  _i3.GUserProfileDetails get owner;
  String get G__typename;
  String? get routeUpdatedAt;
  _i4.GBounds? get bounds;
  _i4.GLatLng get startPoint;
  List<_i4.GLatLng> get route;
  List<_i5.GMobilitySpan> get mobilitySpans;
  Object? get routeSource;
  List<_i5.GEditSpan> get editSpans;
  List<_i6.GWaypointDetails> get waypoints;
  List<_i7.GPinDetails> get pins;
}

class GTripFullData
    implements GTripFull, GTripSummary, _i5.GTripRoute, _i5.GTripRouteEditing {
  const GTripFullData({
    required this.id,
    required this.title,
    this.date,
    this.status,
    required this.description,
    this.coverImage,
    this.snapshot,
    required this.imageCount,
    required this.owner,
    this.G__typename = 'TripType',
    this.routeUpdatedAt,
    this.bounds,
    required this.startPoint,
    required this.route,
    required this.mobilitySpans,
    this.routeSource,
    required this.editSpans,
    required this.waypoints,
    required this.pins,
  });

  factory GTripFullData.fromJson(Map<String, dynamic> json) {
    return GTripFullData(
      id: (json['id'] as String),
      title: (json['title'] as String),
      date: json['date'] == null ? null : (json['date'] as String),
      status: json['status'] == null
          ? null
          : _i1.GTripStatus.fromJson((json['status'] as String)),
      description: (json['description'] as String),
      coverImage: json['coverImage'] == null
          ? null
          : _i2.GStoredFileData.fromJson(
              (json['coverImage'] as Map<String, dynamic>)),
      snapshot: json['snapshot'] == null
          ? null
          : _i2.GStoredFileData.fromJson(
              (json['snapshot'] as Map<String, dynamic>)),
      imageCount: (json['imageCount'] as int),
      owner: _i3.GUserProfileDetailsData.fromJson(
          (json['owner'] as Map<String, dynamic>)),
      G__typename: (json['__typename'] as String),
      routeUpdatedAt: json['routeUpdatedAt'] == null
          ? null
          : (json['routeUpdatedAt'] as String),
      bounds: json['bounds'] == null
          ? null
          : _i4.GBoundsData.fromJson((json['bounds'] as Map<String, dynamic>)),
      startPoint: _i4.GLatLngData.fromJson(
          (json['startPoint'] as Map<String, dynamic>)),
      route: (json['route'] as List<dynamic>)
          .map((_$e) => _i4.GLatLngData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      mobilitySpans: (json['mobilitySpans'] as List<dynamic>)
          .map((_$e) =>
              _i5.GMobilitySpanData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      routeSource:
          json['routeSource'] == null ? null : (json['routeSource'] as Object),
      editSpans: (json['editSpans'] as List<dynamic>)
          .map((_$e) =>
              _i5.GEditSpanData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      waypoints: (json['waypoints'] as List<dynamic>)
          .map((_$e) =>
              _i6.GWaypointDetailsData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
      pins: (json['pins'] as List<dynamic>)
          .map((_$e) =>
              _i7.GPinDetailsData.fromJson((_$e as Map<String, dynamic>)))
          .toList(),
    );
  }

  final String id;

  final String title;

  final String? date;

  final _i1.GTripStatus? status;

  final String description;

  final _i2.GStoredFileData? coverImage;

  final _i2.GStoredFileData? snapshot;

  final int imageCount;

  final _i3.GUserProfileDetailsData owner;

  final String G__typename;

  final String? routeUpdatedAt;

  final _i4.GBoundsData? bounds;

  final _i4.GLatLngData startPoint;

  final List<_i4.GLatLngData> route;

  final List<_i5.GMobilitySpanData> mobilitySpans;

  final Object? routeSource;

  final List<_i5.GEditSpanData> editSpans;

  final List<_i6.GWaypointDetailsData> waypoints;

  final List<_i7.GPinDetailsData> pins;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['id'] = this.id;
    _$result['title'] = this.title;
    final _$dateValue = this.date;
    _$result['date'] = _$dateValue == null ? null : _$dateValue;
    final _$statusValue = this.status;
    _$result['status'] = _$statusValue == null ? null : _$statusValue.toJson();
    _$result['description'] = this.description;
    final _$coverImageValue = this.coverImage;
    _$result['coverImage'] =
        _$coverImageValue == null ? null : _$coverImageValue.toJson();
    final _$snapshotValue = this.snapshot;
    _$result['snapshot'] =
        _$snapshotValue == null ? null : _$snapshotValue.toJson();
    _$result['imageCount'] = this.imageCount;
    _$result['owner'] = this.owner.toJson();
    _$result['__typename'] = this.G__typename;
    final _$routeUpdatedAtValue = this.routeUpdatedAt;
    _$result['routeUpdatedAt'] =
        _$routeUpdatedAtValue == null ? null : _$routeUpdatedAtValue;
    final _$boundsValue = this.bounds;
    _$result['bounds'] = _$boundsValue == null ? null : _$boundsValue.toJson();
    _$result['startPoint'] = this.startPoint.toJson();
    _$result['route'] = this.route.map((_$e) => _$e.toJson()).toList();
    _$result['mobilitySpans'] =
        this.mobilitySpans.map((_$e) => _$e.toJson()).toList();
    final _$routeSourceValue = this.routeSource;
    _$result['routeSource'] =
        _$routeSourceValue == null ? null : _$routeSourceValue;
    _$result['editSpans'] = this.editSpans.map((_$e) => _$e.toJson()).toList();
    _$result['waypoints'] = this.waypoints.map((_$e) => _$e.toJson()).toList();
    _$result['pins'] = this.pins.map((_$e) => _$e.toJson()).toList();
    return _$result;
  }

  GTripFullData copyWith({
    String? id,
    String? title,
    String? date,
    bool dateIsSet = false,
    _i1.GTripStatus? status,
    bool statusIsSet = false,
    String? description,
    _i2.GStoredFileData? coverImage,
    bool coverImageIsSet = false,
    _i2.GStoredFileData? snapshot,
    bool snapshotIsSet = false,
    int? imageCount,
    _i3.GUserProfileDetailsData? owner,
    String? G__typename,
    String? routeUpdatedAt,
    bool routeUpdatedAtIsSet = false,
    _i4.GBoundsData? bounds,
    bool boundsIsSet = false,
    _i4.GLatLngData? startPoint,
    List<_i4.GLatLngData>? route,
    List<_i5.GMobilitySpanData>? mobilitySpans,
    Object? routeSource,
    bool routeSourceIsSet = false,
    List<_i5.GEditSpanData>? editSpans,
    List<_i6.GWaypointDetailsData>? waypoints,
    List<_i7.GPinDetailsData>? pins,
  }) {
    return GTripFullData(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date != null || dateIsSet ? date : this.date,
      status: status != null || statusIsSet ? status : this.status,
      description: description ?? this.description,
      coverImage:
          coverImage != null || coverImageIsSet ? coverImage : this.coverImage,
      snapshot: snapshot != null || snapshotIsSet ? snapshot : this.snapshot,
      imageCount: imageCount ?? this.imageCount,
      owner: owner ?? this.owner,
      G__typename: G__typename ?? this.G__typename,
      routeUpdatedAt: routeUpdatedAt != null || routeUpdatedAtIsSet
          ? routeUpdatedAt
          : this.routeUpdatedAt,
      bounds: bounds != null || boundsIsSet ? bounds : this.bounds,
      startPoint: startPoint ?? this.startPoint,
      route: route ?? this.route,
      mobilitySpans: mobilitySpans ?? this.mobilitySpans,
      routeSource: routeSource != null || routeSourceIsSet
          ? routeSource
          : this.routeSource,
      editSpans: editSpans ?? this.editSpans,
      waypoints: waypoints ?? this.waypoints,
      pins: pins ?? this.pins,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripFullData &&
            id == other.id &&
            title == other.title &&
            date == other.date &&
            status == other.status &&
            description == other.description &&
            coverImage == other.coverImage &&
            snapshot == other.snapshot &&
            imageCount == other.imageCount &&
            owner == other.owner &&
            G__typename == other.G__typename &&
            routeUpdatedAt == other.routeUpdatedAt &&
            bounds == other.bounds &&
            startPoint == other.startPoint &&
            _gqlUtils.listEquals(route, other.route) &&
            _gqlUtils.listEquals(mobilitySpans, other.mobilitySpans) &&
            routeSource == other.routeSource &&
            _gqlUtils.listEquals(editSpans, other.editSpans) &&
            _gqlUtils.listEquals(waypoints, other.waypoints) &&
            _gqlUtils.listEquals(pins, other.pins));
  }

  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        title,
        date,
        status,
        description,
        coverImage,
        snapshot,
        imageCount,
        owner,
        G__typename,
        routeUpdatedAt,
        bounds,
        startPoint,
        _gqlUtils.listHash(route),
        _gqlUtils.listHash(mobilitySpans),
        routeSource,
        _gqlUtils.listHash(editSpans),
        _gqlUtils.listHash(waypoints),
        _gqlUtils.listHash(pins));
  }

  @override
  String toString() {
    return 'GTripFullData(id: $id, title: $title, date: $date, status: $status, description: $description, coverImage: $coverImage, snapshot: $snapshot, imageCount: $imageCount, owner: $owner, G__typename: $G__typename, routeUpdatedAt: $routeUpdatedAt, bounds: $bounds, startPoint: $startPoint, route: $route, mobilitySpans: $mobilitySpans, routeSource: $routeSource, editSpans: $editSpans, waypoints: $waypoints, pins: $pins)';
  }
}
