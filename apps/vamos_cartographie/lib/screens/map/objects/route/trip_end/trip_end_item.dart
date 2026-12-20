import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/route/endpoint_style.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/badge/badge_style.dart';
import 'package:path_editor/path_editor.dart';

final class TripEndItem extends PointItem {
  TripEndItem({
    required this.object,
    required this.worldPosition,
    required this.polyline,
    required this.ongoingMobility,
    this.zIndex = ZIndex.content,
  });

  /// La même arrivée, devant tout ce qui se saisit : c'est là qu'on prend
  /// la fin de la route pour la glisser.
  TripEndItem get asHandle => TripEndItem(
    object: object,
    worldPosition: worldPosition,
    polyline: polyline,
    ongoingMobility: ongoingMobility,
    zIndex: ZIndex.handle,
  );

  @override
  final int zIndex;
  @override
  final MapTripEnd object;

  /// Route du trip, ou null si elle n'a pas encore deux points.
  final RoutePolyline? polyline;
  @override
  final WorldOffset worldPosition;

  /// Modalité du dernier tracé, tant que le voyage n'est pas terminé : le bout
  /// de la route dit alors par quoi on continue, et non qu'on est arrivé.
  ///
  /// Null pour un voyage terminé (ou dont la route n'a pas de span) : c'est
  /// alors le drapeau d'arrivée.
  final MobilityType? ongoingMobility;

  @override
  ScreenLength get visualRadius => 12.px;
  @override
  ScreenLength get hitRadius => 16.px;

  /// L'arrivée est la dernière position de la route.
  @override
  HitDetail? hitDetail(WorldOffset p) {
    final polyline = this.polyline;
    return polyline == null ? null : RouteHitDetail(polyline.maxPosition);
  }

  @override
  DragDetail? dragDetail(WorldOffset p) {
    final polyline = this.polyline;
    return polyline == null ? null : RouteDragDetail(polyline.project(p));
  }

  /// Rayon de la pastille de modalité. Égal à [visualRadius], comme
  /// [BadgeStyle.build] le demande.
  static const _badgeRadius = 12.0;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    final mobility = ongoingMobility;
    if (mobility == null) return EndpointStyle.end(worldPosition);
    return BadgeStyle.build(
      anchor: worldPosition,
      color: MobilityAppearances.of(mobility).color,
      glyph: MobilityAppearances.glyphOf(mobility),
      look: BadgeStyle.resolver.resolve(context),
      radius: _badgeRadius,
    );
  }
}
