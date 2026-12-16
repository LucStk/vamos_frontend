import 'package:latlong2/latlong.dart';

/// Les catégories de points d'intérêt OpenStreetMap que le serveur sait
/// chercher (via Overpass). [key] est la clé du serveur
/// (`geosearch/poi_categories.py`) : ne la renommer qu'avec lui.
enum PoiCategory {
  eau('eau', 'Eau potable'),
  camping('camping', 'Campings'),
  abri('abri', 'Refuges et abris'),
  hebergement('hebergement', 'Gîtes et hôtels'),
  ravitaillement('ravitaillement', 'Ravitaillement'),
  restauration('restauration', 'Restaurants et cafés'),
  velo('velo', 'Réparation vélo'),
  toilettes('toilettes', 'Toilettes et douches'),
  pointDeVue('point_de_vue', 'Points de vue'),
  gare('gare', 'Gares');

  const PoiCategory(this.key, this.label);

  final String key;
  final String label;

  static final _byKey = {for (final c in values) c.key: c};

  /// Null pour une clé que cette version de l'app ne connaît pas.
  static PoiCategory? fromKey(String key) => _byKey[key];
}

/// Un objet OpenStreetMap : un point d'eau, un camping...
class PointOfInterest {
  const PointOfInterest({
    required this.id,
    required this.category,
    required this.position,
    this.name,
  });

  /// Identifiant OSM : "node/123", "way/456".
  final String id;
  final PoiCategory category;
  final LatLng position;
  final String? name;
}

/// Les points d'une zone. [truncated] : la limite du serveur est atteinte,
/// la zone en contient d'autres.
class PoiPage {
  const PoiPage({required this.points, required this.truncated});

  final List<PointOfInterest> points;
  final bool truncated;
}
