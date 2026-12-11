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
