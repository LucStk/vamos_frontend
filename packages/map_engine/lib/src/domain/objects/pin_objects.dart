import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:trip_application/trip_application.dart';

/// Épingle flottante sur la carte.
final class MapPin extends MapObject {
  final PinId id;
  final TripId tripId;
  const MapPin({required this.id, required this.tripId});

  @override
  bool get isDraggable => true;

  @override
  bool operator ==(Object other) => other is MapPin && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
