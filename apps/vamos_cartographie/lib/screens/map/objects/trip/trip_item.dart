import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/trip/style/trip_style.dart';

final class TripItem extends LineItem {
  TripItem({
    required this.object,
    required this.worldSegments,
    this.color,
    this.isHitTestable = true,
  });

  /// Le même, que le doigt traverse.
  TripItem get untouchable => TripItem(
    object: object,
    worldSegments: worldSegments,
    color: color,
    isHitTestable: false,
  );

  @override
  final bool isHitTestable;

  @override
  final MapTrip object;

  @override
  final List<WorldSegment> worldSegments;

  /// Couleur propre au voyage. `null` : le bleu-gris du style par défaut.
  final Color? color;

  /// Demi-largeur du contour au repos (avant `look.widthScale`).
  @override
  ScreenLength get visualRadius => 2.25.px;

  @override
  ScreenLength get hitRadius => 14.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => TripStyle.build(
    path,
    TripStyle.resolver.resolve(context),
    radius: visualRadius,
    color: color,
  );
}
