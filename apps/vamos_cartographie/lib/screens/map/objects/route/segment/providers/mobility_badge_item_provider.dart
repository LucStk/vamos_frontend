import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_queries.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_ranges_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/geometry/polyline_midpoint.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/mobility_badge_item.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/providers/segment_item_provider.dart';

part 'mobility_badge_item_provider.g.dart';

/// Un item par section : ne se reconstruit que si SA plage ou la géométrie change.
@Riverpod(keepAlive: true)
MobilityBadgeItem? mobilityBadgeItem(
  Ref ref,
  TripId tripId,
  MobilitySpanId id,
  MapCameraReader cameraReader,
) {
  final geometry = ref.watch(
    segmentItemProvider(
      tripId,
      id,
      cameraReader,
    ).select((m) => m?.worldSegments),
  );

  final mobilityType = ref.watch(
    mobilitySpanProvider(tripId, id).select((m) => m.mobilityType),
  );

  final extent = ref.watch(
    mobilitySpanExtentsProvider(tripId).select((m) => m[id]?.vertices),
  );

  if (geometry == null) return null;
  final midPoint = polylineMidpoint(geometry);
  if (midPoint == null) return null;

  // Position continue au milieu du span (même repère que startIndex).
  final routePosition = extent != null
      ? (extent.first + extent.last) / 2.0
      : 0.0;

  return MobilityBadgeItem(
    glyph: MobilityAppearances.glyphOf(mobilityType),
    appearance: MobilityAppearances.of(mobilityType),
    worldPosition: midPoint.position,
    routePosition: routePosition,
    angle: midPoint.angle,
    object: MapMobilitySpan(tripId : tripId, id : id),
  );
}
