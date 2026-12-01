import 'package:latlong2/latlong.dart';
import 'package:map_engine/src/mode_engine/slots.dart';

const gpsTraceSlot = Slot<GpsTrace>('gpsTrace');

/// Trace GPS accumulée pendant l'enregistrement terrain.
///
/// Les points viennent du capteur GPS du téléphone (via [UserLocationNotifier]).
/// Le mode [GpsRecordingMode] expose [addPoint] pour les empiler.
class GpsTrace {
  const GpsTrace({
    this.points = const [],
  });

  /// Points GPS ordonnés (du plus ancien au plus récent).
  final List<LatLng> points;

  GpsTrace add(LatLng point) => GpsTrace(points: [...points, point]);

  bool get isEmpty => points.isEmpty;
  bool get hasSegment => points.length >= 2;
  int get length => points.length;
}
