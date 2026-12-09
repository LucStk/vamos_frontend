import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';

/// Une épingle plantée dans la carte : la pointe de son aiguille sur le point
/// désigné, sa tête ronde au-dessus. Le curseur et les pins la partagent ;
/// la tête d'un pin peut porter l'icône de sa nature.
///
/// Dessinée debout, pointe en (0, 0), tête vers le haut ; en px écran.
abstract final class PushPinStyle {
  /// Hauteur, de la pointe au haut de la tête, en px.
  static const height = 32.0;

  static const _headRadius = 10.0;
  static const _head = Offset(0, -height + _headRadius);
  static const _glyphPx = 13.0;
  static const _outline = Color(0xF2FFFFFF);
  static const _needle = Color(0xFF616161);

  static final _needlePath = Path()
    ..addPolygon(const [
      Offset(0, 0),
      Offset(-1.2, -14),
      Offset(1.2, -14),
    ], true);

  static final _headOutlinePath = Path()
    ..addOval(Rect.fromCircle(center: _head, radius: _headRadius + 1.5));

  static final _headPath = Path()
    ..addOval(Rect.fromCircle(center: _head, radius: _headRadius));

  /// L'épingle de couleur [color] ; [glyph], tracé SVG d'une icône (grille
  /// 24 x 24), se dessine en blanc dans sa tête.
  static DrawCommand build({
    required WorldOffset anchor,
    required Color color,
    String? glyph,
  }) => DrawGroup([
    DrawAnchoredPath(
      anchor: anchor,
      path: _needlePath,
      style: const Fill(_needle),
    ),
    DrawAnchoredPath(
      anchor: anchor,
      path: _headOutlinePath,
      style: const Fill(_outline),
    ),
    DrawAnchoredPath(anchor: anchor, path: _headPath, style: Fill(color)),
    if (glyph != null)
      DrawAnchoredPath(
        anchor: anchor,
        path: GlyphPaths.anchored(
          IconGlyph(glyph),
          sizePx: _glyphPx,
        ).shift(_head),
        style: glyphStyle(
          IconGlyph(glyph),
          const Color(0xFFFFFFFF),
          sizePx: _glyphPx,
        ),
      ),
  ]);

  /// L'épingle se touche sur toute sa hauteur, avec la marge [padPx] du
  /// doigt.
  static bool isHitAt(
    WorldOffset p, {
    required WorldOffset tip,
    required double zoomScale,
    required double padPx,
  }) {
    final d = (p.value - tip.value) * zoomScale;
    return d.dx.abs() <= _headRadius + padPx &&
        d.dy >= -height - padPx &&
        d.dy <= padPx;
  }
}
