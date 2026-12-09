import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';

/// Une punaise plantée dans la carte : la pointe de son aiguille sur le point
/// désigné, la tête au-dessus. Le curseur et les pins la partagent.
///
/// Dessinée debout, pointe en (0, 0), tête vers le haut ; en px écran.
abstract final class PushPinStyle {
  /// Hauteur, de la pointe au haut de la tête, en px.
  static const height = 28.0;

  static const _halfWidth = 9.0;
  static const _outline = Color(0xF2FFFFFF);
  static const _needle = Color(0xFF616161);

  static Path _rrect(double l, double t, double r, double b, double radius) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)));

  static final _needlePath = Path()
    ..addPolygon(const [
      Offset(0, 0),
      Offset(-1.2, -12),
      Offset(1.2, -12),
    ], true);

  /// La tête : un plateau, un fût, un chapeau.
  static final _head = Path()
    ..addPath(_rrect(-8, -15, 8, -11, 2), Offset.zero)
    ..addPath(_rrect(-4.5, -24, 4.5, -14, 1), Offset.zero)
    ..addPath(_rrect(-7, -28, 7, -23, 2.5), Offset.zero);

  static final _headOutline = Path()
    ..addPath(_rrect(-9.5, -16.5, 9.5, -9.5, 3), Offset.zero)
    ..addPath(_rrect(-6, -25.5, 6, -12.5, 2), Offset.zero)
    ..addPath(_rrect(-8.5, -29.5, 8.5, -21.5, 3.5), Offset.zero);

  static DrawCommand build({
    required WorldOffset anchor,
    required Color color,
  }) => DrawGroup([
    DrawAnchoredPath(
      anchor: anchor,
      path: _needlePath,
      style: const Fill(_needle),
    ),
    DrawAnchoredPath(
      anchor: anchor,
      path: _headOutline,
      style: const Fill(_outline),
    ),
    DrawAnchoredPath(anchor: anchor, path: _head, style: Fill(color)),
  ]);

  /// La punaise se touche sur toute sa hauteur, avec la marge [padPx] du
  /// doigt.
  static bool isHitAt(
    WorldOffset p, {
    required WorldOffset tip,
    required double zoomScale,
    required double padPx,
  }) {
    final d = (p.value - tip.value) * zoomScale;
    return d.dx.abs() <= _halfWidth + padPx &&
        d.dy >= -height - padPx &&
        d.dy <= padPx;
  }
}
