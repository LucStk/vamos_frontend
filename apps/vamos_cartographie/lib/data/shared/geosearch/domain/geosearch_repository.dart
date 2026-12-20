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

  /// Les points d'intérêt de [categories] dans [bounds] (au plus 1° de côté).
  /// Lève une GeosearchFailure en cas d'erreur.
  Future<PoiPage> pointsOfInterest(
    MapLatLngBounds bounds,
    Set<PoiCategory> categories,
  );
}
