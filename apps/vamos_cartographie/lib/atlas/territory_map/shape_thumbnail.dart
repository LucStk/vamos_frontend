import 'dart:math' as math;
// `Path` nommément : latlong2 en a un (générique, pour lisser une trace) et
// Dart donne la priorité à un paquet sur `dart:ui`, donc sans ça c'est le sien
// qui gagnerait — en silence.
// import 'dart:ui' show Path;

import 'package:domain_core/domain_core.dart' show MapLatLngBounds;
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

/// La forme d'un territoire, ajustée à sa boîte, sans fond ni échelle.
///
/// C'est une vignette : on la reconnaît ou on ne la reconnaît pas, elle ne
/// sert pas à situer. D'où l'absence de tout repère — ni mer, ni voisins, ni
/// nord.
///
/// La latitude passe par **Mercator** et non en degrés, pour que la forme soit
/// celle qu'on a l'habitude de voir : la France en degrés paraît une fois et
/// demie plus large que haute, alors qu'elle est presque carrée.
class ShapeThumbnail extends CustomPainter {
  const ShapeThumbnail({
    required this.rings,
    required this.bounds,
    required this.fill,
    required this.stroke,
    this.margin = 10,
  });

  /// Un anneau par morceau, en degrés.
  final List<List<LatLng>> rings;

  /// La boîte à faire tenir dans le carré.
  ///
  /// Elle n'est pas toujours utilisable : le monde entier a ses deux bords sur
  /// l'antiméridien, et `+180°` peut revenir à `−180°` selon la normalisation
  /// des longitudes. On se rabat alors sur l'étendue des anneaux eux-mêmes.
  ///
  /// Elle a la priorité quand elle est bonne, et ce n'est pas un détail : le
  /// contour d'un territoire peut dépasser sa boîte de cadrage — la France
  /// inclut la Guyane — et cadrer sur les anneaux rapetisserait la métropole
  /// pour faire tenir un morceau lointain.
  final MapLatLngBounds bounds;

  final Color fill;
  final Color stroke;
  final double margin;

  /// L'abscisse Mercator d'une longitude, **en radians**.
  ///
  /// Le passage en radians n'est pas cosmétique : [_y] rend le logarithme
  /// d'une tangente, donc une grandeur où l'unité vaut un radian de longitude
  /// à l'équateur. Mélanger des degrés en x et cette grandeur en y écrase la
  /// hauteur d'un facteur 180/π — la France y paraît soixante fois plus large
  /// que haute au lieu de 1,04.
  static double _x(double longitude) => longitude * math.pi / 180;

  /// L'ordonnée Mercator d'une latitude, au rayon près — seuls les rapports
  /// comptent ici, donc le rayon se simplifie.
  static double _y(double latitude) {
    final clamped = latitude.clamp(-85.0, 85.0);
    return math.log(math.tan(math.pi / 4 + clamped * math.pi / 360));
  }

  /// L'étendue à cadrer, en projection : celle de [bounds] si elle tient
  /// debout, sinon celle des anneaux. `null` s'il n'y a rien à mesurer.
  (double, double, double, double)? _frame() {
    final west = _x(bounds.west);
    final east = _x(bounds.east);
    if (east > west) {
      return (west, _y(bounds.south), east, _y(bounds.north));
    }

    double? x0, y0, x1, y1;
    for (final ring in rings) {
      for (final point in ring) {
        final x = _x(point.longitude);
        final y = _y(point.latitude);
        x0 = x0 == null ? x : math.min(x0, x);
        x1 = x1 == null ? x : math.max(x1, x);
        y0 = y0 == null ? y : math.min(y0, y);
        y1 = y1 == null ? y : math.max(y1, y);
      }
    }
    if (x0 == null || y0 == null || x1 == null || y1 == null) return null;
    return (x0, y0, x1, y1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(
      margin,
      margin,
      size.width - 2 * margin,
      size.height - 2 * margin,
    );
    if (box.width <= 0 || box.height <= 0) return;

    final extent = _frame();
    if (extent == null) return;
    final (west, south, east, north) = extent;
    final width = east - west;
    final height = north - south;
    if (width <= 0 || height <= 0) return;

    // Le plus contraint des deux axes décide : la forme tient en entier.
    final scale = math.min(box.width / width, box.height / height);
    final midX = (west + east) / 2;
    final midY = (south + north) / 2;
    Offset at(LatLng point) => Offset(
      box.center.dx + (_x(point.longitude) - midX) * scale,
      // L'écran descend quand la latitude monte.
      box.center.dy - (_y(point.latitude) - midY) * scale,
    );

    final path = Path();
    for (final ring in rings) {
      if (ring.length < 3) continue;
      path.addPolygon([for (final point in ring) at(point)], true);
    }

    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.2        ..color = stroke,
    );
  }

  @override
  bool shouldRepaint(ShapeThumbnail old) =>
      !listEquals(old.rings, rings) ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.margin != margin;
}
