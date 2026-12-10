import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

/// Position continue sur la géométrie de la route (même repère que
/// `MobilitySpanFields.startIndex`) : partie entière = index du point,
/// partie décimale = avancement vers le suivant.
final class RouteHitDetail extends HitDetail {
  const RouteHitDetail(this.position);
  final double position;
}

/// Touche sur un jour de la route : où, et dans quel morceau (span de
/// mobilité) du jour.
final class DayRunHitDetail extends HitDetail {
  const DayRunHitDetail(this.position, this.spanId);

  /// Même repère que [RouteHitDetail.position].
  final double position;
  final SpanId spanId;
}

/// Position continue sur la géométrie de la route (même repère que `startIndex`).
final class RouteDragDetail extends DragDetail {
  const RouteDragDetail(this.position);
  final double position;
}
