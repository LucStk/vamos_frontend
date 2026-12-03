import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_frontier_provider.dart';
import 'package:vamos_cartographie/map/objects/route/endpoint_style.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/map/objects/shared/badge/badge_style.dart';

final class TripEndItem extends PointItem {
  TripEndItem({
    required this.object,
    required this.worldPosition,
    required this.polyline,
    required this.ongoingMobility,
    required this.frontier,
  });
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

  /// Frontière avec le tracé non validé, quand il prolonge l'arrivée : le
  /// marqueur devient alors la poignée qui décide jusqu'où la route va, au
  /// lieu d'ouvrir une sélection de portion.
  final RouteFrontier? frontier;

  @override
  ScreenLength get visualRadius => 12.px;
  @override
  ScreenLength get hitRadius => 16.px;

  /// L'arrivée est la dernière position de la route — ou, si un tracé la
  /// prolonge, la frontière entre les deux : le mode distingue les deux gestes
  /// au type du détail.
  @override
  HitDetail? hitDetail(WorldOffset p) {
    final frontier = this.frontier;
    if (frontier != null) return FrontierHitDetail(frontier.routeEnd);
    final polyline = this.polyline;
    return polyline == null ? null : RouteHitDetail(polyline.maxPosition);
  }

  @override
  DragDetail? dragDetail(WorldOffset p) {
    final frontier = this.frontier;
    if (frontier != null) {
      return FrontierDragDetail(
        // Arrondi au sommet : la coupe tombera là, parce que les calques
        // (provenance, mobilité) indexent par sommet, des deux côtés.
        //
        // La route garde au moins son premier segment : la vider est l'affaire
        // de la corbeille, pas de la frontière.
        frontier.line.project(p, min: 1).roundToDouble(),
      );
    }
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
