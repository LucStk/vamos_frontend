import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/badge/badge_style.dart';

/// Un point d'intérêt OpenStreetMap : une petite pastille à la couleur et
/// au pictogramme de sa catégorie, centrée sur le point.
final class PoiItem extends PointItem {
  PoiItem({
    required this.object,
    required this.color,
    required this.glyph,
    this.isHitTestable = true,
  });

  /// Le même, que le doigt traverse.
  PoiItem get untouchable => PoiItem(
    object: object,
    color: color,
    glyph: glyph,
    isHitTestable: false,
  );

  @override
  final bool isHitTestable;

  @override
  final MapPoi object;

  final Color color;
  final IconGlyph glyph;

  @override
  WorldOffset get worldPosition => object.position;

  /// Plus petite que celle d'une étape : ces points accompagnent la carte,
  /// ils ne sont pas le voyage.
  static const _radius = 9.0;

  /// Doit rester égal au rayon passé à [BadgeStyle.build].
  @override
  ScreenLength get visualRadius => _radius.px;

  @override
  ScreenLength get hitRadius => MapPoi.reach.px;

  /// Au-dessus des tracés des voyages.
  @override
  int get zIndex => ZIndex.marker;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => BadgeStyle.build(
    anchor: worldPosition,
    color: color,
    glyph: glyph,
    look: BadgeStyle.resolver.resolve(context),
    radius: _radius,
  );
}
