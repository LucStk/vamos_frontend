// objects/segment/badge/mobility_badge_item.dart
import 'package:domain_core/domain_core.dart';

import 'package:map_canvas/map_canvas.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/segment_appearance.dart';
import 'package:vamos_cartographie/map/objects/shared/badge/badge_style.dart';

final class MobilityBadgeItem extends PointItem {
  MobilityBadgeItem({
    required this.object,
    required this.worldPosition,
    required this.appearance,
    required this.glyph,
    required this.routePosition,
  });
  @override
  int zIndex = ZIndex.content + 2;

  /// Transparent au hit-test : les taps et drags traversent la pastille
  /// et atteignent le [SegmentItem] en dessous, qui porte déjà le
  /// [MapMobilitySpan]. Sans cet override, [SceneItem.isHitTestable]
  /// délègue à [object.isHitTestable] — ici un [MapMobilitySpan], donc
  /// `true` — et la pastille capture les gestes à tort.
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

  @override
  HitDetail? hitDetail(WorldOffset p) => RouteHitDetail(routePosition);

  @override
  DragDetail? dragDetail(WorldOffset p) => RouteDragDetail(routePosition);

  /// Rayon de la pastille au repos. Doit rester égal à
  /// `MobilityBadgeStyle._radius`.
  @override
  ScreenLength get visualRadius => 10.px;

  /// Plus large que le visuel : une cible de 22 px de diamètre est en
  /// dessous du minimum tactile confortable.
  @override
  ScreenLength get hitRadius => 18.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => BadgeStyle.build(
    anchor: worldPosition,
    color: appearance.color,
    glyph: glyph,
    look: BadgeStyle.resolver.resolve(context),
  );
}
