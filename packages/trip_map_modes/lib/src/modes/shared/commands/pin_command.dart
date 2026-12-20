import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:path_editor/path_editor.dart';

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

/// Le pin [pinId] suit le doigt, en [position] : ici seulement, rien ne part
/// au serveur avant [CommitPinMove].
final class PatchPinPosition extends Command<Done> {
  const PatchPinPosition({
    required this.tripId,
    required this.pinId,
    required this.position,
  });
  final TripId tripId;
  final PinId pinId;
  final WorldOffset position;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    h
        .forTrip(tripId)
        .pinEditor
        .patchPinPosition(pinId, h.camera.worldOffsetToLatLng(position));
    return const Done();
  }
}

/// Le pin [pinId] est lâché : sa position part au serveur, et le
/// déplacement devient un pas d'Annuler / Rétablir.
final class CommitPinMove extends Command<Done> {
  const CommitPinMove({required this.tripId, required this.pinId});
  final TripId tripId;
  final PinId pinId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    final trip = h.forTrip(tripId);
    final from = trip.pinEditor.serverPosition(pinId);
    final result = await trip.pinEditor.commitPin(pinId);
    result.fold((_) {}, (pin) {
      if (from != null && from != pin.position) {
        trip.history.recordAfter(
          PinMoveStep(pin: pinId, from: from, to: pin.position),
        );
      }
    });
    return const Done();
  }
}

/// Supprime le pin [pinId].
final class DeletePin extends Command<Done> {
  const DeletePin({required this.tripId, required this.pinId});
  final TripId tripId;
  final PinId pinId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    await h.forTrip(tripId).pinEditor.deletePin(pinId);
    return const Done();
  }
}

/// Supprime le calque désigné sur la carte ; Annuler le rend.
final class DropSketch extends Command<Done> {
  const DropSketch({required this.tripId, required this.sketchId});
  final TripId tripId;
  final Id<StoredSketch> sketchId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    h.forTrip(tripId).sketchEditor.dispatch(.dropSketch(sketchId));
    return const Done();
  }
}
