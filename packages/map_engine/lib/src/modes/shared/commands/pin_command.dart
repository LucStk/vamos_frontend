import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/mode_engine/mode_engine.dart';
import 'package:trip_application/trip_application.dart';

/// Pose un pin du voyage [tripId] en [position]. Renvoie son identifiant,
/// null si le serveur a refusé.
final class CreatePin extends Command<PinId> {
  const CreatePin({required this.tripId, required this.position});
  final TripId tripId;
  final WorldOffset position;

  @override
  Future<PinId?> handle(AppCommandScope h) => valueOrNull(
    h
        .forTrip(tripId)
        .pinEditor
        .createPin(h.camera.worldOffsetToLatLng(position))
        .then((r) => r.map((pin) => pin.id)),
  );
}
