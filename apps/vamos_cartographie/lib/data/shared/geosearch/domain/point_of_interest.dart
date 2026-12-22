import 'package:latlong2/latlong.dart';

/// Les catégories de points d'intérêt OpenStreetMap que le serveur sait
/// chercher (via Overpass). [key] est la clé du serveur
/// (`geosearch/poi_categories.py`) : ne la renommer qu'avec lui.
enum PoiCategory {
  eau('eau', [
    'eau potable',
    'point d eau',
    'fontaine',
    'source',
    'robinet',
    'drinking water',
    'fountain',
    'spring',
  ]),
  camping('camping', ['camping', 'tente', 'campsite', 'tent']),
  abri('abri', ['refuge', 'abri', 'cabane', 'bivouac', 'hut', 'shelter']),
  hebergement('hebergement', [
    'hebergement',
    'hotel',
    'gite',
    'auberge de jeunesse',
    'chambre d hote',
    'chalet',
    'guesthouse',
    'hostel',
  ]),
  ravitaillement('ravitaillement', [
    'ravitaillement',
    'supermarche',
    'epicerie',
    'boulangerie',
    'courses',
    'supermarket',
    'grocery',
    'bakery',
    'resupply',
  ]),
  restauration('restauration', ['restaurant', 'restauration', 'cafe']),
  velo('velo', [
    'velo',
    'reparation velo',
    'magasin de velo',
    'bike repair',
    'bicycle',
  ]),
  toilettes('toilettes', ['toilettes', 'wc', 'douche', 'toilet', 'shower']),
  pointDeVue('point_de_vue', ['point de vue', 'panorama', 'viewpoint']),
  gare('gare', ['gare', 'train', 'station']);

  const PoiCategory(this.key, this.keywords);

  final String key;

  /// Ce qu'on peut taper pour trouver la catégorie, quelle que soit la langue
  /// de l'app : en minuscules, sans accents ni apostrophes (voir
  /// [matching]).
  final List<String> keywords;

  static final _byKey = {for (final c in values) c.key: c};

  /// Le zoom à partir duquel la catégorie est demandée. En deçà, trop de
  /// points pour une carte lisible. Les campings, assez rares et utiles pour
  /// prévoir une étape, se voient de plus haut.
  double get minZoom => this == camping ? 9 : 12;

  /// Null pour une clé que cette version de l'app ne connaît pas.
  static PoiCategory? fromKey(String key) => _byKey[key];

  /// Les catégories que [query] commence à nommer ("font" : l'eau), dès deux
  /// lettres. Chaque mot d'un mot-clé compte : "potable" trouve l'eau.
  static List<PoiCategory> matching(String query) {
    final typed = _normalize(query);
    if (typed.length < 2) return const [];
    final singular = _singular(typed);
    return [
      for (final category in values)
        if (category.keywords.any(
          (k) => ' $k'.contains(' $typed') || _singular(k) == singular,
        ))
          category,
    ];
  }

  static String _normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll(RegExp('[^a-z0-9]+'), ' ')
      .trim();

  /// "points de vue" et "point de vue" se valent.
  static String _singular(String text) =>
      text.split(' ').map((w) => w.replaceFirst(RegExp(r's$'), '')).join(' ');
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
