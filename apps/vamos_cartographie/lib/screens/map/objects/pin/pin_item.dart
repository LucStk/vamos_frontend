import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/poi_category_display.dart';
import 'package:vamos_cartographie/screens/shared/waypoint/waypoint_kind_display.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/pin/push_pin_style.dart';

/// Un pin du voyage : une épingle plantée librement sur la carte, non liée à
/// la route. Rouge, ou de la couleur de sa nature (à défaut, de l'aménité où
/// elle est posée), dont l'icône orne alors la tête. Elle se déplace au doigt.
final class PinItem extends PointItem {
  PinItem({
    required this.object,
    required this.worldPosition,
    this.kind,
    this.poi,
  });

  /// La nature du pin.
  final WaypointKind? kind;

  /// La catégorie de l'aménité liée. Sans elle ni [kind] : une épingle
  /// rouge, tête nue.
  final PoiCategory? poi;

  @override
  final MapPin object;
  @override
  final WorldOffset worldPosition;

  static const _color = Color(
    0xFFE53935,
  ); // rouge vif, distinctif des waypoints

  @override
  ScreenLength get visualRadius => 9.px;

  @override
  ScreenLength get hitRadius => 20.px;

  @override
  int get zIndex => ZIndex.marker;

  @override
  bool isHitAt(WorldOffset p, double zoomScale) => PushPinStyle.isHitAt(
    p,
    tip: worldPosition,
    zoomScale: zoomScale,
    padPx: hitRadius.value / 2,
  );

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    final style = kind?.display;
    final poiStyle = poi?.display;
    return PushPinStyle.build(
      anchor: worldPosition,
      color: style?.color ?? poiStyle?.color ?? _color,
      glyph: style?.svgPath ?? poiStyle?.svgPath,
    );
  }
}
