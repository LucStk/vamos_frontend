import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/segment_appearance.dart';

/// Superpose un motif de tirets selon le [GeometrySource] d'un tronçon.
///
/// - `computed` (Valhalla) : trait plein — confiance maximale.
/// - `matched` (sketch_matching) : tirets longs — bonne confiance.
/// - `drawn` (main levée) et `lined` (outil ligne) : tirets courts —
///   confiance faible.
/// - `gpsRecorded` (trace GPS) : trait plein — confiance maximale.
extension GeometrySourceAppearance on SegmentAppearance {
  /// Renvoie une copie avec le motif de tirets adapté à [source].
  SegmentAppearance withGeometrySource(GeometrySource source) {
    final dash = _dashFor(source);
    if (dash == this.dash) return this;
    return SegmentAppearance(color: color, dash: dash, ties: ties);
  }
}

/// Motif de tirets par niveau de confiance.
List<double>? _dashFor(GeometrySource source) => switch (source) {
  GeometrySource.computed => null, // plein
  GeometrySource.gpsRecorded => null, // plein
  GeometrySource.matched => const [12, 6], // tirets longs
  GeometrySource.drawn || GeometrySource.lined => const [6, 6], // courts
};
