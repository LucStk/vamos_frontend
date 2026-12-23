import 'package:latlong2/latlong.dart';

import 'package:domain_core/domain_core.dart';

import 'place_result.dart';
import 'point_of_interest.dart';

enum SearchMode { auto, place, category }

abstract interface class GeosearchRepository {
  /// Cherche un lieu (nom/adresse) ou une catégorie ("camping") autour de
  /// [lat]/[lon]. Lève une GeosearchFailure en cas d'erreur.
  Future<SearchResponse> search(
    String query, {
    LatLng? origin,
    int limit = 8,
    double? radiusKm,
    SearchMode mode = SearchMode.auto,
  });

  /// Les lignes du tracé d'un itinéraire trouvé par [search]
  /// ([PlaceResult.isRoute]). Lève une GeosearchFailure en cas d'erreur.
  Future<List<List<LatLng>>> routeTrace(String id);

  /// Les arrêts d'une ligne de transport trouvée par [search]. Aucun pour un
  /// sentier ou une véloroute. Lève une GeosearchFailure en cas d'erreur.
  Future<List<RouteStop>> routeStops(String id);

  /// Les points d'intérêt de [categories] dans [bounds] (au plus 3° de côté).
  /// Lève une GeosearchFailure en cas d'erreur.
  Future<PoiPage> pointsOfInterest(
    MapLatLngBounds bounds,
    Set<PoiCategory> categories,
  );
}
