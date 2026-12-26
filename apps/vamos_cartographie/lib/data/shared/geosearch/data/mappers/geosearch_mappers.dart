import 'package:latlong2/latlong.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart'
    show GBikesOnBoard, GResultMode, GRouteKind, GSearchMode;
import 'package:vamos_cartographie/core/mappers/geometry_mappers/bounds_mapper.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/graphql/__generated__/geosearch_fields.data.gql.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/graphql/__generated__/geosearch_queries.data.gql.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/graphql/__generated__/poi_queries.data.gql.dart';
import 'package:vamos_cartographie/data/shared/geosearch/data/graphql/__generated__/route_queries.data.gql.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';

GSearchMode searchModeToGql(SearchMode mode) => switch (mode) {
  SearchMode.auto => GSearchMode.AUTO,
  SearchMode.place => GSearchMode.PLACE,
  SearchMode.category => GSearchMode.CATEGORY,
};

GRouteKind routeKindToGql(RouteKind kind) => switch (kind) {
  RouteKind.hiking => GRouteKind.HIKING,
  RouteKind.bicycle => GRouteKind.BICYCLE,
  RouteKind.train => GRouteKind.TRAIN,
  RouteKind.ferry => GRouteKind.FERRY,
  RouteKind.bus => GRouteKind.BUS,
};

PlaceResult placeFromFields(GPlaceResultFieldsData f) => PlaceResult(
  id: f.id,
  name: f.name,
  subtitle: f.subtitle,
  position: f.position.toLatLng(),
  category: f.category,
  distanceM: f.distanceM,
  bbox: f.bounds?.toMapBounds(),
  bikes: switch (f.bikes) {
    GBikesOnBoard.YES => BikesOnBoard.yes,
    GBikesOnBoard.SOME => BikesOnBoard.some,
    GBikesOnBoard.NO => BikesOnBoard.no,
    GBikesOnBoard.gUnknownEnumValue || null => null,
  },
);

SearchResponse searchResponseFromData(GSearchPlacesData data) {
  final response = data.searchPlaces;
  final category = response.category;

  return SearchResponse(
    isCategory: response.mode == GResultMode.CATEGORY,
    category: category == null
        ? null
        : SearchCategory(key: category.key, label: category.label),
    results: response.results.map(placeFromFields).toList(),
  );
}

/// Les points d'une catégorie inconnue de cette version de l'app sont
/// laissés de côté.
PoiPage poiPageFromData(GPointsOfInterestData data) {
  final response = data.pointsOfInterest;
  return PoiPage(
    truncated: response.truncated,
    points: [
      for (final p in response.points)
        if (PoiCategory.fromKey(p.category) case final category?)
          PointOfInterest(
            id: p.id,
            category: category,
            name: p.name,
            position: p.position.toLatLng(),
          ),
    ],
  );
}

/// Une ligne au format « encoded polyline », 5 décimales : l'écart à chaque
/// sommet, latitude puis longitude, par paquets de 5 bits.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0, lat = 0, lng = 0;

  int next() {
    var result = 0, shift = 0, byte = 0;
    do {
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    return result.isOdd ? -(result >> 1) - 1 : result >> 1;
  }

  while (index < encoded.length) {
    lat += next();
    lng += next();
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}

List<RouteStop> routeStopsFromData(GRouteStopsData data) => [
  for (final stop in data.routeStops)
    RouteStop(name: stop.name, position: stop.position.toLatLng()),
];
