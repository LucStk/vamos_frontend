import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';

/// Les zones demandées pour les points d'intérêt.
abstract final class PoiArea {
  /// Côté maximal accepté par le serveur, en degrés, moins une marge pour
  /// l'arrondi qu'il applique.
  static const maxSpanDeg = 0.95;

  /// On demande la vue agrandie de ce facteur : un petit déplacement reste
  /// dans la zone déjà chargée, sans nouvelle requête.
  static const growth = 2.0;

  /// La zone à demander pour [view] : la vue agrandie de [growth] (moins si
  /// le serveur la refuserait). Null si la vue elle-même est trop grande.
  static MapLatLngBounds? around(MapLatLngBounds view) {
    final height = view.north - view.south;
    final width = view.east - view.west;
    if (height > maxSpanDeg || width > maxSpanDeg || width < 0) return null;

    final factor = math.min(
      growth,
      maxSpanDeg / math.max(math.max(height, width), 1e-9),
    );
    final dLat = height * (factor - 1) / 2;
    final dLng = width * (factor - 1) / 2;
    return MapLatLngBounds(
      north: math.min(view.north + dLat, 90),
      south: math.max(view.south - dLat, -90),
      east: math.min(view.east + dLng, 180),
      west: math.max(view.west - dLng, -180),
    );
  }

  /// [outer] contient-elle toute la zone [inner] ?
  static bool covers(MapLatLngBounds outer, MapLatLngBounds inner) =>
      outer.north >= inner.north &&
      outer.south <= inner.south &&
      outer.east >= inner.east &&
      outer.west <= inner.west;
}
