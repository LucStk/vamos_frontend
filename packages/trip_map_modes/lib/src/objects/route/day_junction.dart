import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

/// La jonction entre deux jours, à la halte [endsAt] qui termine le premier :
/// un repère sur la route. Le toucher ouvre le jour qui commence là.
final class MapDayJunction extends MapObject {
  const MapDayJunction({
    required this.tripId,
    required this.endsAt,
    required this.nextDayEndsAt,
  });

  final TripId tripId;
  final WaypointId endsAt;

  /// La halte qui termine le jour suivant, celui qui commence à cette
  /// jonction (son identité, comme pour `MapDaySegment`). Null : c'est le
  /// dernier jour.
  final WaypointId? nextDayEndsAt;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapDayJunction &&
      other.tripId == tripId &&
      other.endsAt == endsAt;

  @override
  int get hashCode => Object.hash(tripId, endsAt);
}
