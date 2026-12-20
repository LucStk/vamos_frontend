import 'dart:ui';

import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/segment_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/style/segment_look.dart';

/// Les trois couches d'un segment, séparées pour qu'un item composé de
/// plusieurs tronçons (un jour bicolore) puisse les empiler par couche.
typedef SegmentLayers = ({
  DrawCommand? halo,
  DrawCommand casing,
  DrawCommand main,
});

abstract final class SegmentStyle {
  /// Largeur de base de référence (6.5 px) : sert à exprimer les ratios
  /// ci-dessous avec les valeurs d'origine. Doit rester égale à
  /// `SegmentItem.visualRadius * 2`.
  static const _base = 6.5;

  /// Composition dans l'ordre hovered → selected → dragging : à 1, le
  /// dernier trait actif l'emporte.
  static const resolver = StyleResolver<SegmentLook>(
    base: SegmentLook(widthScale: 0.7, casing: 1.5, halo: 0, lift: 0),
    traits: {
      VisualTrait.dimmed: SegmentLook(
        widthScale: 0.7,
        casing: 1.5,
        halo: 0,
        lift: 0,
        opacity: dimmedOpacity,
      ),
      VisualTrait.hovered: SegmentLook(
        widthScale: 5 / _base,
        casing: 1.5,
        halo: 5,
        lift: 0.15,
      ),
      VisualTrait.selected: SegmentLook(
        widthScale: 9 / _base,
        casing: 2,
        halo: 4,
        lift: 0,
      ),
      VisualTrait.dragging: SegmentLook(
        widthScale: 7 / _base,
        casing: 2,
        halo: 16,
        lift: 0.2,
      ),
    },
  );

  /// Opacité d'un trait écarté de la scène.
  static const dimmedOpacity = 0.25;

  static const _casingColor = Color(0xD9FFFFFF); // blanc ~85 %
  static const _white = Color(0xFFFFFFFF);

  /// Les traverses d'une voie ferrée : des barres claires en travers du rail,
  /// et le vide entre deux. En pixels écran, comme les tirets.
  static const _tie = 2.5;
  static const _tieGap = 5.5;

  static Color _fade(Color c, double opacity) =>
      opacity >= 1 ? c : c.withValues(alpha: c.a * opacity);

  /// Halo, liseré et trait principal d'un tronçon, séparément.
  static SegmentLayers layers(
    Path path,
    SegmentAppearance a,
    SegmentLook look, {
    required ScreenLength radius,
  }) {
    if (a.selection) return _selection(path, a, look, radius: radius);
    final dash = a.dash == null ? null : [for (final d in a.dash!) d.px];
    // Un rail se dessine plein : ce sont ses traverses qui le font
    // reconnaître, et un pointillé sous un autre ne dirait plus rien.
    final mainDash = a.ties ? null : dash;
    // Cap rond sur un pointillé : il "bave" quand l'épaisseur s'anime.
    final cap = mainDash == null ? StrokeCap.round : StrokeCap.butt;

    Stroke stroke(Color c, double w, {List<Length>? dash}) =>
        Stroke(c, width: w.px, dash: dash, cap: cap, join: StrokeJoin.round);

    final o = look.opacity;
    final mainColor = _fade(Color.lerp(a.color, _white, look.lift)!, o);
    final width = radius.value * 2 * look.widthScale;
    final outer = width + look.casing * 2;

    // Le trait du rail, puis ses traverses par-dessus : de la largeur du
    // rail, elles le barrent de part en part.
    DrawCommand rail() => DrawGroup([
      DrawPath(path: path, style: stroke(mainColor, width)),
      DrawPath(
        path: path,
        style: Stroke(
          _fade(_casingColor, o),
          width: width.px,
          dash: [_tie.px, _tieGap.px],
          cap: StrokeCap.butt,
          join: StrokeJoin.round,
        ),
      ),
    ]);

    return (
      // Halo : toujours plein, même pour un segment pointillé.
      halo: look.halo > 0.1
          ? DrawPath(
              path: path,
              style: stroke(
                _fade(a.color.withValues(alpha: 0.30), o),
                outer + look.halo,
              ),
            )
          : null,
      // Liseré : pointillé aussi, sinon il comblerait les vides.
      casing: DrawPath(
        path: path,
        style: stroke(_fade(_casingColor, o), outer, dash: mainDash),
      ),
      main: a.ties
          ? rail()
          : DrawPath(
              path: path,
              style: stroke(mainColor, width, dash: mainDash),
            ),
    );
  }

  /// Ce que la bande d'une sélection déborde du trait et de son liseré (px).
  static const _selectionExtra = 4.0;

  /// Une bande translucide, à peine plus large qu'un trait : on voit à travers
  /// elle les calques qu'elle sélectionne. C'est l'aura du jour sélectionné
  /// (`DaySegmentItem`) : elle suit le look (survol, sélection) et s'efface
  /// avec lui.
  static SegmentLayers _selection(
    Path path,
    SegmentAppearance a,
    SegmentLook look, {
    required ScreenLength radius,
  }) {
    final width =
        radius.value * 2 * look.widthScale + look.casing * 2 + _selectionExtra;
    return (
      halo: null,
      casing: const DrawGroup([]),
      main: DrawPath(
        path: path,
        style: Stroke(
          _fade(a.color, look.opacity),
          width: width.px,
          cap: StrokeCap.round,
          join: StrokeJoin.round,
        ),
      ),
    );
  }

  /// Look résolu, plus données de base, donne les commandes de dessin.
  /// Comportement identique à avant : halo, liseré, puis trait.
  static DrawCommand build(
    Path path,
    SegmentAppearance a,
    SegmentLook look, {
    required ScreenLength radius,
  }) {
    final l = layers(path, a, look, radius: radius);
    return DrawGroup([if (l.halo != null) l.halo!, l.casing, l.main]);
  }
}
