import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/atlas/domain/territory.dart';

/// Un morceau de territoire : son contour, et ses trous.
///
/// Les trous existent ici et pas dans [Territory] : la planche ne peint que
/// des formes pleines, mais le test au doigt en a besoin — un point dans le
/// Lesotho ne doit pas répondre « Afrique du Sud ».
typedef TerritoryPart = ({List<LatLng> outline, List<List<LatLng>> holes});

/// Un territoire tel que le client le garde : sans rôle.
///
/// [Territory] décrit un territoire **dans une planche** — son contour dépend
/// de ce qu'il y joue, et il n'est pas le même en cadre qu'en enfant. Celui-ci
/// est le territoire lui-même, dessiné à l'échelle où il apparaît dans son
/// parent, et c'est le client qui décide ensuite ce qu'il en fait.
final class StoredTerritory {
  const StoredTerritory({
    required this.id,
    required this.parentId,
    required this.name,
    required this.level,
    required this.bounds,
    required this.colorIndex,
    required this.parts,
  });

  final TerritoryId id;
  final TerritoryId? parentId;
  final String name;
  final TerritoryLevel level;

  /// La boîte de cadrage, celle sur laquelle la caméra se cale.
  final MapLatLngBounds bounds;

  /// La teinte, posée à l'import : deux frères qui se touchent n'ont jamais la
  /// même. C'est une classe et non une couleur ; la palette est à l'affichage.
  final int colorIndex;

  /// Les morceaux, vides tant que les contours n'ont pas rejoint l'ossature.
  final List<TerritoryPart> parts;

  /// Le même territoire, avec ses contours.
  StoredTerritory withParts(List<TerritoryPart> parts) => StoredTerritory(
    id: id,
    parentId: parentId,
    name: name,
    level: level,
    bounds: bounds,
    colorIndex: colorIndex,
    parts: parts,
  );

  /// Le territoire tel qu'une planche le dessine : les contours seulement.
  ///
  /// Les trous ne passent pas — la planche peint des aplats, et un aplat troué
  /// laisserait voir le fond de carte au travers d'une enclave qu'elle peint
  /// elle-même par-dessus.
  Territory asTerritory() => Territory(
    id: id,
    name: name,
    level: level,
    parentId: parentId,
    bounds: bounds,
    outline: parts.isEmpty ? null : [for (final part in parts) part.outline],
    colorIndex: colorIndex,
  );

  /// `true` si [point] tombe dans ce territoire, trous exclus.
  bool holds(LatLng point) {
    if (point.latitude < bounds.south ||
        point.latitude > bounds.north ||
        point.longitude < bounds.west ||
        point.longitude > bounds.east) {
      // La boîte d'abord : elle écarte presque tout en quatre comparaisons.
      // Un morceau écarté du cadrage peut en sortir, et c'est assumé — on ne
      // vise pas la Guyane sur une planche de France.
      return false;
    }
    if (parts.isEmpty) {
      // L'ossature arrive avant les contours : la boîte fait alors seule le
      // test. C'est plus large que le territoire, mais un appui répond tout
      // de suite au lieu de ne rien faire pendant le téléchargement.
      return true;
    }
    for (final part in parts) {
      if (!_encloses(part.outline, point)) continue;
      if (part.holes.any((hole) => _encloses(hole, point))) continue;
      return true;
    }
    return false;
  }

  /// La surface de la boîte, pour départager deux territoires qui se
  /// chevauchent : le plus serré gagne.
  double get spread =>
      (bounds.north - bounds.south) * (bounds.east - bounds.west);
}

/// Lancer de rayon : on compte les côtés que franchit une demi-droite partant
/// du point. Un nombre impair veut dire dedans.
///
/// Écrit à la main parce que Dart n'a pas de géométrie, et c'est tout ce dont
/// on a besoin : quelques dizaines de côtés, sur deux ou trois candidats que
/// les boîtes ont déjà retenus.
bool _encloses(List<LatLng> ring, LatLng point) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i];
    final b = ring[j];
    final straddles =
        (a.latitude > point.latitude) != (b.latitude > point.latitude);
    if (!straddles) continue;
    final crossing =
        (b.longitude - a.longitude) *
            (point.latitude - a.latitude) /
            (b.latitude - a.latitude) +
        a.longitude;
    if (point.longitude < crossing) inside = !inside;
  }
  return inside;
}
