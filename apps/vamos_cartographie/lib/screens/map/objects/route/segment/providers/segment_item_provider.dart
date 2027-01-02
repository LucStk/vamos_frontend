import 'dart:math' as math;

import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_polyline_provider.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_queries.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_ranges_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/route_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/segment_item.dart';

part 'segment_item_provider.g.dart';

@Riverpod(keepAlive: true)
SegmentItem? segmentItem(
  Ref ref,
  TripId tripId,
  MobilitySpanId id,
  MapCameraReader cameraReader,
) {
  final mobilityType = ref.watch(
    mobilitySpanProvider(tripId, id).select((m) => m.mobilityType),
  );

  // Seuls les sommets servent ici : sélectionner `.vertices` (un record, donc
  // comparé par valeur) évite de reconstruire le segment si seule la nature
  // d'une borne change.
  final range = ref.watch(
    mobilitySpanExtentsProvider(tripId).select((m) => m[id]?.vertices),
  );

  final polyline = ref.watch(routePolylineProvider(tripId, cameraReader));
  if (range == null || polyline == null) return null;

  // La route est déjà projetée : on y prend les segments de la plage.
  final points = polyline.points;
  final last = math.min(range.last, points.length - 1);
  if (range.first >= last) return null;

  return SegmentItem(
    polyline: polyline,
    // Sur les calques, une sélection grise ; pour un visiteur, la couleur de
    // la mobilité (voir `routeAppearance`).
    appearance: routeAppearance(ref, mobilityType),
    worldSegments: [
      for (var i = range.first; i < last; i++) (points[i], points[i + 1]),
    ],
    object: MapMobilitySpan(tripId: tripId, id: id),
  );
}
