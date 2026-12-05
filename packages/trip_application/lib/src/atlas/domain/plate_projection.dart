import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';

/// Projection fixe d'une planche de l'Atlas : Mercator, calée sur l'emprise
/// du cadre.
///
/// Rien ne se promène ici — la planche n'a pas de caméra. Un point est projeté
/// en coordonnées **normalisées** (0 à 1 dans l'emprise du cadre), et c'est le
/// widget qui les met à l'échelle de ses pixels. D'où deux choses : ce calcul
/// est du Dart pur, testable sans Flutter, et le contour projeté d'un enfant
/// ne se recalcule qu'au changement de cadre, pas à chaque image.
///
/// [aspect] est la largeur sur la hauteur de l'emprise **en Mercator** : c'est
/// lui qui dit au widget comment caler la planche dans sa boîte sans déformer
/// les formes.
final class PlateProjection {
  const PlateProjection._(this._x0, this._y0, this._width, this._height);

  /// L'emprise du cadre, rapportée au carré du monde Mercator.
  factory PlateProjection.fit(MapLatLngBounds bounds) {
    final x0 = _worldX(bounds.west);
    var x1 = _worldX(bounds.east);
    // Un cadre à cheval sur l'antiméridien (les Fidji, la Russie) a son est
    // à l'ouest de son ouest : on le déroule au-delà de 1.
    if (x1 <= x0) x1 += 1;
    final y0 = _worldY(bounds.north);
    final y1 = _worldY(bounds.south);
    return PlateProjection._(
      x0,
      y0,
      math.max(x1 - x0, _minSpan),
      math.max(y1 - y0, _minSpan),
    );
  }

  /// Emprise dégénérée (un point) : on évite la division par zéro plutôt que
  /// de refuser de dessiner.
  static const _minSpan = 1e-9;

  static const _maxLat = 85.05112878; // limite de la projection Mercator

  final double _x0;
  final double _y0;
  final double _width;
  final double _height;

  double get aspect => _width / _height;

  /// Position de [point] dans le cadre : 0 à 1 d'ouest en est et du nord au
  /// sud. En dehors du cadre, les valeurs sortent de [0, 1] — au widget de
  /// découper.
  ({double fx, double fy}) project(LatLng point) {
    var x = _worldX(point.longitude);
    // Le cadre déroulé va au-delà de 1 : un point de l'autre côté de
    // l'antiméridien doit l'être aussi.
    if (x < _x0) x += 1;
    return (
      fx: (x - _x0) / _width,
      fy: (_worldY(point.latitude) - _y0) / _height,
    );
  }

  /// Longitude rapportée au carré du monde : 0 à -180°, 1 à 180°.
  static double _worldX(double lng) => (((lng + 180) % 360 + 360) % 360) / 360;

  /// Latitude Mercator rapportée au carré du monde : 0 au pôle nord, 1 au sud.
  static double _worldY(double lat) {
    final rad = lat.clamp(-_maxLat, _maxLat) * math.pi / 180;
    return (1 - math.log(math.tan(rad) + 1 / math.cos(rad)) / math.pi) / 2;
  }
}
