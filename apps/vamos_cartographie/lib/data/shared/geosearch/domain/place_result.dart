import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

/// Modèles de domaine de la recherche de lieux.
///
/// La position est exposée en lat/lon bruts : si vous avez un type géo commun
/// (LatLng, GeoPoint...), faites la conversion dans mappers/geosearch_mappers.dart.
//
class SearchCategory {
  const SearchCategory({required this.key, required this.label});

  final String key;
  final String label;
}

/// Les vélos à bord d'une ligne de transport.
enum BikesOnBoard {
  yes,

  /// Sous conditions : certains départs, vélo démonté, selon la place...
  some,
  no,
}

class PlaceResult {
  const PlaceResult({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.position,
    required this.category,
    this.distanceM,
    this.bbox,
    this.bikes,
  });

  final String id;
  final String name;
  final String subtitle;
  final LatLng position;

  /// Tag OSM, par exemple "tourism:camp_site". Un itinéraire :
  /// "route:hiking" ou "route:bicycle". Une ligne : "route:train",
  /// "route:ferry" ou "route:bus".
  final String category;

  /// Un GR, une véloroute ou une ligne de transport, dont la carte peut montrer le tracé.
  bool get isRoute => category.startsWith('route:');

  /// Une ligne de train, de ferry ou de bus.
  bool get isTransitLine =>
      const {'route:train', 'route:ferry', 'route:bus'}.contains(category);

  /// `null` pour une ligne dont on ne sait pas si elle prend les vélos.
  final BikesOnBoard? bikes;

  /// Présent uniquement pour une recherche par catégorie.
  final int? distanceM;

  /// [minLon, minLat, maxLon, maxLat], pour cadrer la carte (villes, zones).
  final MapLatLngBounds? bbox;
}

/// Un arrêt de bus, une gare ou un port, sur une ligne de transport.
class RouteStop {
  const RouteStop({required this.position, this.name});

  final String? name;
  final LatLng position;
}

class SearchResponse {
  const SearchResponse({
    required this.isCategory,
    required this.results,
    this.category,
  });

  static const empty = SearchResponse(isCategory: false, results: []);

  /// true si le serveur a interprété la saisie comme une catégorie ("camping").
  final bool isCategory;
  final SearchCategory? category;
  final List<PlaceResult> results;
}
