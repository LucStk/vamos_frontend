import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Un point en mètres, dans le repère d'une [LocalProjection].
typedef XY = ({double x, double y});

/// Projection équirectangulaire locale, centrée sur [origin] : x vers l'est,
/// y vers le nord, en mètres.
///
/// Assez précise sur l'étendue d'un tracé (quelques dizaines de km : erreur
/// relative de l'ordre de 1e-3), et bien plus simple qu'une vraie projection.
class LocalProjection {
  LocalProjection(this.origin)
    : _cosLat = math.cos(origin.latitude * math.pi / 180);

  /// Rayon moyen de la Terre, en mètres.
  static const earthRadius = 6371008.8;

  final LatLng origin;
  final double _cosLat;

  static const _deg = math.pi / 180;

  XY toXY(double lat, double lon) => (
    x: (lon - origin.longitude) * _deg * earthRadius * _cosLat,
    y: (lat - origin.latitude) * _deg * earthRadius,
  );

  XY project(LatLng p) => toXY(p.latitude, p.longitude);

  LatLng unproject(double x, double y) => LatLng(
    origin.latitude + y / earthRadius / _deg,
    origin.longitude + x / (earthRadius * _cosLat) / _deg,
  );
}
