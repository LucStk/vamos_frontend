import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/objects/route/endpoint_style.dart';

/// La jonction entre deux jours : un petit point plein, du vert du départ et
/// liseré de blanc comme lui, car c'est là que commence un nouveau jour. Le
/// toucher ouvre ce jour.
final class DayJunctionItem extends PointItem {
  DayJunctionItem({required this.object, required this.worldPosition});

  @override
  final MapDayJunction object;
  @override
  final WorldOffset worldPosition;

  @override
  ScreenLength get visualRadius => EndpointStyle.junctionRadius.px;

  /// Large : le point est petit, on le vise au doigt.
  @override
  ScreenLength get hitRadius => 14.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => EndpointStyle.junction(worldPosition);
}
