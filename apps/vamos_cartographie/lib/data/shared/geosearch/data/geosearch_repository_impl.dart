import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/geosearch_failures.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/geosearch_remote_datasource.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/mappers/geosearch_exceptions_mappers.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/mappers/geosearch_mappers.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';

class GeosearchRepositoryImpl implements GeosearchRepository {
  const GeosearchRepositoryImpl(this._datasource);

  final GeosearchRemoteDatasource _datasource;

  // Si vos repositories renvoient un Either/Result plutôt que de lever des
  // failures, adaptez uniquement cette méthode.
  @override
  Future<SearchResponse> search(
    String query, {
    LatLng? origin,
    int limit = 8,
    double? radiusKm,
    SearchMode mode = SearchMode.auto,
  }) async {
    try {
      final data = await _datasource.searchPlaces(
        query: query,
        origin: origin,
        limit: limit,
        radiusKm: radiusKm,
        mode: searchModeToGql(mode),
      );
      return searchResponseFromData(data);
    } on GeosearchRequestException catch (e) {
      throw e.toFailure();
    } on TimeoutException {
      throw const SearchUnavailableFailure();
    }
  }

  @override
  Future<PoiPage> pointsOfInterest(
    MapLatLngBounds bounds,
    Set<PoiCategory> categories,
  ) async {
    try {
      final data = await _datasource.pointsOfInterest(
        bounds: bounds,
        categories: [for (final c in categories) c.key],
        limit: _poiLimit,
      );
      return poiPageFromData(data);
    } on GeosearchRequestException catch (e) {
      throw e.toFailure();
    } on TimeoutException {
      throw const PoiUnavailableFailure();
    }
  }

  @override
  Future<List<List<LatLng>>> routeTrace(String id) async {
    try {
      final data = await _datasource.routeTrace(id);
      return [for (final line in data.routeTrace) decodePolyline(line)];
    } on GeosearchRequestException catch (e) {
      throw e.toFailure();
    } on TimeoutException {
      throw const SearchUnavailableFailure();
    }
  }

  @override
  Future<List<RouteStop>> routeStops(String id) async {
    try {
      return routeStopsFromData(await _datasource.routeStops(id));
    } on GeosearchRequestException catch (e) {
      throw e.toFailure();
    } on TimeoutException {
      throw const SearchUnavailableFailure();
    }
  }

  @override
  Future<List<PlaceResult>> routesAt(
    LatLng position,
    RouteKind kind, {
    required double radiusM,
  }) async {
    try {
      final data = await _datasource.routesAt(
        position: position,
        kind: routeKindToGql(kind),
        radiusM: radiusM,
      );
      return data.routesAt.map(placeFromFields).toList();
    } on GeosearchRequestException catch (e) {
      throw e.toFailure();
    } on TimeoutException {
      throw const SearchUnavailableFailure();
    }
  }

  /// Au-delà, la carte serait illisible ; le serveur accepte jusqu'à 500.
  static const _poiLimit = 300;
}
