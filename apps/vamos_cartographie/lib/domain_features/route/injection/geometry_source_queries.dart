import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_ranges_provider.dart';
import 'package:path_editor/path_editor.dart';

part 'geometry_source_queries.g.dart';

/// [GeometrySource] dominant pour un span de modalité.
///
/// Cherche le [EditSpan] qui couvre le milieu du span de modalité. Si aucun
/// edit span n'existe (lecture seule), renvoie [GeometrySource.computed].
@Riverpod(keepAlive: true)
GeometrySource mobilitySpanGeometrySource(
  Ref ref,
  TripId tripId,
  MobilitySpanId mobilitySpanId,
) {
  final range = ref.watch(
    mobilitySpanExtentsProvider(tripId).select((m) => m[mobilitySpanId]),
  );
  if (range == null) return GeometrySource.computed;

  final edits = ref.watch(editSpansProvider(tripId));
  if (edits.isEmpty) return GeometrySource.computed;

  // Point médian du span de modalité.
  final mid = (range.vertices.first + range.vertices.last) ~/ 2;

  // Le dernier edit span dont le startIndex ≤ mid le contient.
  final edit = edits
      .where((e) => e.startIndex <= mid)
      .lastOrNull;

  return edit?.geometrySource ?? GeometrySource.computed;
}
