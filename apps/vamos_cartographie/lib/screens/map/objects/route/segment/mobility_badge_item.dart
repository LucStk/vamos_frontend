// objects/segment/badge/mobility_badge_item.dart
import 'dart:math' as math;
import 'dart:ui';

import 'package:domain_core/domain_core.dart';

import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/segment_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/badge/badge_style.dart';

/// L'icône de la mobilité d'une section, posée le long de son trait.
///
/// Pas de pastille : ni disque, ni liseré, ni halo. Un rond posé sur la carte
/// se prend pour un bouton, et celui-ci n'en est pas — c'est le trait qu'on
/// touche. L'icône se contente donc de la couleur du trait, juste à côté de
/// lui pour ne pas s'y confondre.
final class MobilityBadgeItem extends PointItem {
  MobilityBadgeItem({
    required this.object,
    required this.worldPosition,
    required this.appearance,
    required this.glyph,
    required this.routePosition,
    required this.angle,
  });
  @override
  int zIndex = ZIndex.content + 2;

  /// Transparent au hit-test : les taps et drags traversent l'icône et
  /// atteignent le [SegmentItem] en dessous, qui porte déjà le
  /// [MapMobilitySpan]. Sans cet override, [SceneItem.isHitTestable]
  /// délègue à [object.isHitTestable] — ici un [MapMobilitySpan], donc
  /// `true` — et l'icône capturerait les gestes à tort.
  @override
  bool get isHitTestable => false;

  @override
  final MapMobilitySpan object;

  @override
  final WorldOffset worldPosition;

  /// Partagée avec la ligne : même source de vérité, la table des
  /// modalités. Construite par le provider, pas déduite ici.
  final SegmentAppearance appearance;

  final IconGlyph glyph;

  /// Position continue sur la route (même repère que `startIndex`).
  final double routePosition;

  /// Direction du trait à cet endroit (radians, repère monde) : l'icône s'en
  /// écarte perpendiculairement.
  final double angle;

  /// Taille de l'icône au repos, en pixels.
  static const _glyphPx = 16.0;

  /// Air entre le trait et l'icône : la demi-épaisseur du trait
  /// (`SegmentItem.visualRadius`) et de quoi les séparer à l'œil.
  static const _gap = 3.25 + 2;

  /// En deçà, la perpendiculaire est horizontale à l'œil : le trait monte ou
  /// descend, et aucun de ses côtés n'est le dessus. Une tolérance, et non
  /// zéro : `cos(π/2)` ne vaut pas tout à fait zéro, et le côté choisi
  /// sauterait d'un bord à l'autre d'un trait vertical au suivant.
  static const _flat = 1e-3;

  @override
  HitDetail? hitDetail(WorldOffset p) => RouteHitDetail(routePosition);

  @override
  DragDetail? dragDetail(WorldOffset p) => RouteDragDetail(routePosition);

  /// Jusqu'où le dessin s'écarte de l'ancre : l'icône est décalée sur le
  /// côté, et c'est son bord le plus lointain qui compte.
  @override
  ScreenLength get visualRadius => (_gap + _glyphPx).px;

  /// Rien à toucher ici (voir [isHitTestable]) : la valeur n'a pas d'usage,
  /// mais le contrat la demande.
  @override
  ScreenLength get hitRadius => visualRadius;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    // Même dynamique que les pastilles pour l'état de la scène (une section
    // écartée s'efface, la sélectionnée grossit un peu) : seuls le disque et
    // le halo manquent.
    final look = BadgeStyle.resolver.resolve(context);
    final size = (_glyphPx * look.scale).roundToDouble();
    final color = appearance.color;
    // Perpendiculaire au trait, du côté du dessus : sous le trait, l'icône
    // se lit moins bien, et c'est là qu'un trait horizontal la mettait. Dans
    // ce repère, x et y suivent le monde, et y descend. Sur un trait
    // vertical, pas de dessus : elle va à droite.
    final away = _gap + size / 2;
    final normal = Offset(-math.sin(angle), math.cos(angle));
    final above = normal.dy.abs() < _flat
        ? (normal.dx < 0 ? -normal : normal)
        : (normal.dy > 0 ? -normal : normal);
    final offset = above * away;

    return DrawAnchoredPath(
      anchor: worldPosition,
      path: GlyphPaths.anchored(glyph, sizePx: size).shift(offset),
      style: glyphStyle(
        glyph,
        color.withValues(alpha: color.a * look.opacity),
        sizePx: size,
      ),
    );
  }
}
