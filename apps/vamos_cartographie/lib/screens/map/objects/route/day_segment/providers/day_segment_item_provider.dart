import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_polyline_provider.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/span_queries.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/helpers/section_slice.dart';
import 'package:vamos_cartographie/screens/map/objects/route/day_segment/day_segment_item.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/route_appearance.dart';
// + vos imports habituels : route_store, route_polyline_provider,
//   mobilitySpanProvider, MobilityAppearances, sliceBetween, projectLine...

part 'day_segment_item_provider.g.dart';

@Riverpod(keepAlive: true)
DaySegmentItem? daySegmentItem(
  Ref ref,
  TripId tripId,
  WaypointId? endsAt,
  MapCameraReader cameraReader,
) {
  final dayRuns = ref.watch(dayRunsProvider(tripId, endsAt));
  final geometry = ref.watch(
    routeStoreProvider(tripId).select((s) => s.route?.current.geometry),
  );
  final polyline = ref.watch(routePolylineProvider(tripId, cameraReader));

  // Ce jour est-il le jour sélectionné (en entier, ou par l'un de ses
  // morceaux) ? Seul ce jour se reconstruit quand la sélection change. Record
  // comparé par valeur ; null : un autre jour, ou aucun.
  final selection = ref.watch(
    modeSelectionProvider.select(
      (s) => switch (s) {
        MapDaySegment(tripId: final t, endsAt: final day)
            when t == tripId && day == endsAt =>
          (spanId: null as SpanId?),
        MapDayRun(tripId: final t, endsAt: final day, :final spanId)
            when t == tripId && day == endsAt =>
          (spanId: spanId as SpanId?),
        _ => null,
      },
    ),
  );
  if (dayRuns == null || geometry == null || polyline == null) return null;

  final runs = <DayRunGeometry>[];
  for (final run in dayRuns.runs) {
    // Les bornes d'un jour sont fractionnaires (anchorPosition d'une halte) :
    // il faut un découpage à positions décimales, qui interpole un point sur
    // le segment où tombe la borne. Le `sliceBetween(geometry, int, int)` ne
    // convient pas ; adaptez à l'équivalent LatLng de `polyline.sliceBetween`
    // (voir la remarque dans la réponse).
    final slice = sliceBetweenPositions(geometry, run.range.from, run.range.to);
    if (slice == null) continue;

    // Adaptez : MobilitySpanId et SpanId sont peut-être deux types distincts.
    final mobilityType = ref.watch(
      mobilitySpanProvider(
        tripId,
        MobilitySpanId(run.mobilityId.value),
      ).select((m) => m.mobilityType),
    );
    runs.add((
      appearance: routeAppearance(ref, mobilityType),
      worldSegments: projectLine(slice, cameraReader.latLngToWorldOffset),
      spanId: run.mobilityId,
      range: run.range,
    ));
  }
  if (runs.isEmpty) return null;

  return DaySegmentItem(
    object: MapDaySegment(tripId: tripId, endsAt: endsAt),
    runs: runs,
    polyline: polyline,
    aura: selection != null,
    auraSpanId: selection?.spanId,
  );
}
