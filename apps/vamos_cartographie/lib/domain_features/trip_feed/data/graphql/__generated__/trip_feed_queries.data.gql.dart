// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart'
    as _i1;
import 'package:vamos_cartographie/core/graphql/__generated__/schema.utils.gql.dart'
    as _gqlUtils;
import 'package:vamos_cartographie/domain_features/trip/data/graphql/__generated__/trip_fields.data.gql.dart'
    as _i2;

class GTripFeedData {
  const GTripFeedData({required this.tripFeed, this.G__typename = 'Query'});

  factory GTripFeedData.fromJson(Map<String, dynamic> json) {
    return GTripFeedData(
      tripFeed: GTripFeedData_tripFeed.fromJson(
        (json['tripFeed'] as Map<String, dynamic>),
      ),
      G__typename: (json['__typename'] as String),
    );
  }

  final GTripFeedData_tripFeed tripFeed;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['tripFeed'] = this.tripFeed.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripFeedData copyWith({
    GTripFeedData_tripFeed? tripFeed,
    String? G__typename,
  }) {
    return GTripFeedData(
      tripFeed: tripFeed ?? this.tripFeed,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripFeedData &&
            tripFeed == other.tripFeed &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, tripFeed, G__typename);
  }

  @override
  String toString() {
    return 'GTripFeedData(tripFeed: $tripFeed, G__typename: $G__typename)';
  }
}

class GTripFeedData_tripFeed {
  const GTripFeedData_tripFeed({
    required this.hasMore,
    required this.trips,
    this.G__typename = 'TripFeedPageType',
  });

  factory GTripFeedData_tripFeed.fromJson(Map<String, dynamic> json) {
    return GTripFeedData_tripFeed(
      hasMore: (json['hasMore'] as bool),
      trips: (json['trips'] as List<dynamic>)
          .map(
            (_$e) => GTripFeedData_tripFeed_trips.fromJson(
              (_$e as Map<String, dynamic>),
            ),
          )
          .toList(),
      G__typename: (json['__typename'] as String),
    );
  }

  final bool hasMore;

  final List<GTripFeedData_tripFeed_trips> trips;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['hasMore'] = this.hasMore;
    _$result['trips'] = this.trips.map((_$e) => _$e.toJson()).toList();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripFeedData_tripFeed copyWith({
    bool? hasMore,
    List<GTripFeedData_tripFeed_trips>? trips,
    String? G__typename,
  }) {
    return GTripFeedData_tripFeed(
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripFeedData_tripFeed &&
            hasMore == other.hasMore &&
            _gqlUtils.listEquals(trips, other.trips) &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      hasMore,
      _gqlUtils.listHash(trips),
      G__typename,
    );
  }

  @override
  String toString() {
    return 'GTripFeedData_tripFeed(hasMore: $hasMore, trips: $trips, G__typename: $G__typename)';
  }
}

class GTripFeedData_tripFeed_trips {
  const GTripFeedData_tripFeed_trips({
    required this.daysCount,
    required this.lengthM,
    this.mainMobility,
    required this.trip,
    this.G__typename = 'DiscoveredTripType',
  });

  factory GTripFeedData_tripFeed_trips.fromJson(Map<String, dynamic> json) {
    return GTripFeedData_tripFeed_trips(
      daysCount: (json['daysCount'] as int),
      lengthM: (json['lengthM'] as num).toDouble(),
      mainMobility: json['mainMobility'] == null
          ? null
          : _i1.GMobilityType.fromJson((json['mainMobility'] as String)),
      trip: _i2.GTripSummaryData.fromJson(
        (json['trip'] as Map<String, dynamic>),
      ),
      G__typename: (json['__typename'] as String),
    );
  }

  final int daysCount;

  final double lengthM;

  final _i1.GMobilityType? mainMobility;

  final _i2.GTripSummaryData trip;

  final String G__typename;

  Map<String, dynamic> toJson() {
    final _$result = <String, dynamic>{};
    _$result['daysCount'] = this.daysCount;
    _$result['lengthM'] = this.lengthM;
    final _$mainMobilityValue = this.mainMobility;
    _$result['mainMobility'] = _$mainMobilityValue == null
        ? null
        : _$mainMobilityValue.toJson();
    _$result['trip'] = this.trip.toJson();
    _$result['__typename'] = this.G__typename;
    return _$result;
  }

  GTripFeedData_tripFeed_trips copyWith({
    int? daysCount,
    double? lengthM,
    _i1.GMobilityType? mainMobility,
    bool mainMobilityIsSet = false,
    _i2.GTripSummaryData? trip,
    String? G__typename,
  }) {
    return GTripFeedData_tripFeed_trips(
      daysCount: daysCount ?? this.daysCount,
      lengthM: lengthM ?? this.lengthM,
      mainMobility: mainMobility != null || mainMobilityIsSet
          ? mainMobility
          : this.mainMobility,
      trip: trip ?? this.trip,
      G__typename: G__typename ?? this.G__typename,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GTripFeedData_tripFeed_trips &&
            daysCount == other.daysCount &&
            lengthM == other.lengthM &&
            mainMobility == other.mainMobility &&
            trip == other.trip &&
            G__typename == other.G__typename);
  }

  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      daysCount,
      lengthM,
      mainMobility,
      trip,
      G__typename,
    );
  }

  @override
  String toString() {
    return 'GTripFeedData_tripFeed_trips(daysCount: $daysCount, lengthM: $lengthM, mainMobility: $mainMobility, trip: $trip, G__typename: $G__typename)';
  }
}
