import 'package:latlong2/latlong.dart';

/// Ce dont la route légitime est faite : les calques qu'elle a parcourus,
/// chacun dans son sens, et le curseur posé sur le dernier.
///
/// Le serveur la garde et en déduit la géométrie de la route chaque fois
/// qu'un de ces calques change : gommer, retracer ou supprimer un calque
/// fait bouger la route. Le client la lit pour savoir quand relire la route.
final class RouteSource {
  const RouteSource({required this.layers, required this.cursor});

  /// Les ids des calques parcourus, dans l'ordre.
  final List<String> layers;

  /// La fin de la route.
  final LatLng cursor;

  /// La route passe par le calque [layer] : le retoucher la change.
  bool uses(String layer) => layers.contains(layer);

  /// Lit le JSON du serveur (`Trip.routeSource`). Null s'il est absent ou
  /// illisible : la route ne garde alors pas ses calques en référence.
  static RouteSource? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final pieces = raw['pieces'];
    final cursor = raw['cursor'];
    if (pieces is! List || cursor is! Map) return null;
    final point = cursor['point'];
    if (point is! Map || point['lat'] is! num || point['lng'] is! num) {
      return null;
    }
    final layers = <String>[];
    for (final p in pieces) {
      if (p is! Map || p['layer'] is! String) return null;
      layers.add(p['layer'] as String);
    }
    return RouteSource(
      layers: List.unmodifiable(layers),
      cursor: LatLng(
        (point['lat'] as num).toDouble(),
        (point['lng'] as num).toDouble(),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RouteSource &&
      other.cursor == cursor &&
      other.layers.length == layers.length &&
      Iterable.generate(
        layers.length,
      ).every((i) => other.layers[i] == layers[i]);

  @override
  int get hashCode => Object.hash(cursor, Object.hashAll(layers));
}
