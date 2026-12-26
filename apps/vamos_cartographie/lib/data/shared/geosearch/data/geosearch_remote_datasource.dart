import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:latlong2/latlong.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart'
    show GBoundsInput, GRouteKind, GSearchMode;
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';

import 'graphql/graphql.dart';

/// Erreur brute de la requête, convertie en GeosearchFailure par le repository
/// (voir mappers/geosearch_exceptions_mappers.dart).
class GeosearchRequestException implements Exception {
  const GeosearchRequestException({this.code, this.message});

  /// extensions.code renvoyé par le serveur : BAD_USER_INPUT, SEARCH_UNAVAILABLE...
  final String? code;
  final String? message;
}

class GeosearchRemoteDatasource {
  const GeosearchRemoteDatasource(this._client);

  final Client _client;

  // Si votre ferry_client_x.dart fournit déjà un helper "requête unique" qui
  // gère erreurs et exceptions, utilisez-le à la place du bloc ci-dessous.
  Future<GSearchPlacesData> searchPlaces({
    required String query,
    LatLng? origin,
    required int limit,
    double? radiusKm,
    required GSearchMode mode,
  }) async {
    final request = GSearchPlacesReq(
      vars: GSearchPlacesVars(
        q: query,
        origin: (origin != null)
            ? Value.present(origin.toGQLInput())
            : Value.absent(),
        limit: limit,
        radiusKm: (radiusKm != null) ? Value.present(radiusKm) : Value.absent(),
        mode: mode,
      ),
      // Le serveur cache déjà les réponses. On évite le cache normalisé de
      // Ferry : les PlaceResult y sont fusionnés par `id`, or `distanceM`
      // dépend de la position de recherche (des réponses d'origines
      // différentes s'écraseraient entre elles).
      fetchPolicy: FetchPolicy.NoCache,
    );

    return _send(request);
  }

  /// Les points d'intérêt de [categories] (clés du serveur) dans [bounds].
  Future<GPointsOfInterestData> pointsOfInterest({
    required MapLatLngBounds bounds,
    required List<String> categories,
    required int limit,
  }) {
    final request = GPointsOfInterestReq(
      vars: GPointsOfInterestVars(
        bounds: GBoundsInput(
          minLng: bounds.west,
          minLat: bounds.south,
          maxLng: bounds.east,
          maxLat: bounds.north,
        ),
        categories: categories,
        limit: limit,
      ),
      // Le serveur garde déjà les zones en cache, et la couche garde la
      // dernière réponse : rien à normaliser.
      fetchPolicy: FetchPolicy.NoCache,
    );
    // Overpass peut prendre plusieurs secondes sur une zone dense.
    return _send(request, timeout: const Duration(seconds: 35));
  }

  Future<GRouteTraceData> routeTrace(String id) => _send(
    GRouteTraceReq(
      vars: GRouteTraceVars(id: id),
      // Un long tracé n'a rien à faire dans le cache normalisé.
      fetchPolicy: FetchPolicy.NoCache,
    ),
  );

  Future<GRouteStopsData> routeStops(String id) => _send(
    GRouteStopsReq(
      vars: GRouteStopsVars(id: id),
      fetchPolicy: FetchPolicy.NoCache,
    ),
  );

  Future<GRoutesAtData> routesAt({
    required LatLng position,
    required GRouteKind kind,
    required double radiusM,
  }) => _send(
    GRoutesAtReq(
      vars: GRoutesAtVars(
        position: position.toGQLInput(),
        kind: kind,
        radiusM: radiusM,
      ),
      // Comme la recherche : le provider garde la réponse le temps du popup.
      fetchPolicy: FetchPolicy.NoCache,
    ),
  );

  Future<TData> _send<TData, TVars>(
    OperationRequest<TData, TVars> request, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final response = await _client.request(request).first.timeout(timeout);

    if (response.hasErrors) {
      final errors = response.graphqlErrors;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.first;
        throw GeosearchRequestException(
          code: first.extensions?['code'] as String?,
          message: first.message,
        );
      }
      throw const GeosearchRequestException(); // linkException : réseau
    }

    final data = response.data;
    if (data == null) throw const GeosearchRequestException();
    return data;
  }
}
