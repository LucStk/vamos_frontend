import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';

/// Un point d'intérêt OpenStreetMap (point d'eau, camping...) affiché en
/// exploration ou dans l'édition d'un voyage. Le reste de ce qu'on en sait
/// (nom, catégorie) vit côté application, retrouvé par [id].
final class MapPoi extends MapObject {
  const MapPoi({required this.id, required this.position});

  /// À quelle distance à l'écran, en pixels, le doigt touche un point
  /// d'intérêt, et ce qu'on y lâche s'y pose.
  static const reach = 14.0;

  /// Identifiant OSM : "node/123", "way/456".
  final String id;

  /// Où se pose le menu quand on le touche.
  final WorldOffset position;

  /// Rien ne s'y accroche : il ne doit pas cacher la route à ce qu'on glisse.
  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapPoi && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
