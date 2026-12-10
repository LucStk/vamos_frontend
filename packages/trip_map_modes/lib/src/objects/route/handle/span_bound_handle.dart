// SelectionHandle : ajoute `implements PolylineHandle`.

import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:trip_map_modes/src/modes/trip_edit/trip_edit.dart';
import 'package:trip_application/trip_application.dart';

final class SpanBoundHandle extends RouteHandle {
  const SpanBoundHandle({
    required this.tripId,
    required this.spanId,
    required this.bound,
  });
  final TripId tripId;
  final MobilitySpanId spanId;
  final SpanBound bound;

  @override
  bool operator ==(Object other) =>
      other is SpanBoundHandle &&
      other.tripId == tripId &&
      other.spanId == spanId;

  @override
  int get hashCode => Object.hash(tripId, spanId);
}
