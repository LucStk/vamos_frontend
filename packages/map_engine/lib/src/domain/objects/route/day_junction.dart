import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:trip_application/trip_application.dart';

/// La jonction entre deux jours, à la halte [endsAt] qui termine le premier :
/// un simple repère sur la route, qu'on ne touche pas.
final class MapDayJunction extends MapObject {
  const MapDayJunction({required this.tripId, required this.endsAt});

  final TripId tripId;
  final WaypointId endsAt;

  @override
  bool get isHitTestable => false;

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
