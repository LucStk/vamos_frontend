import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:trip_map_modes/src/objects/objects.dart';
import 'package:path_editor/path_editor.dart';

/// Pose un pin du voyage [tripId] en [position], lié à l'aménité qui s'y
/// trouve. Renvoie son identifiant, null si le serveur a refusé.
final class CreatePin extends Command<PinId> {
  const CreatePin({required this.tripId, required this.position});
  final TripId tripId;
  final WorldOffset position;

  @override
  Future<PinId?> handle(AppCommandScope h) => valueOrNull(
    h
        .forTrip(tripId)
        .pinEditor
        .createPin(
          // Sur le point même : le curseur s'y pose déjà exactement, et un
          // lieu cherché tout près ne doit pas s'y lier.
          h.poiNear(position, within: 1) ??
              (position: h.camera.worldOffsetToLatLng(position), poi: null),
        )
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
/// déplacement devient un pas d'Annuler / Rétablir. Lâché sur une aménité, il
/// s'y pose et lui est lié ; ailleurs, il n'est plus lié à rien.
final class CommitPinMove extends Command<Done> {
  const CommitPinMove({required this.tripId, required this.pinId});
  final TripId tripId;
  final PinId pinId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    final trip = h.forTrip(tripId);
    final dropped = trip.pinEditor.currentPosition(pinId);
    if (dropped == null) return null;
    final from = trip.pinEditor.serverPlace(pinId);
    final result = await trip.pinEditor.movePin(
      pinId,
      h.poiNear(h.camera.latLngToWorldOffset(dropped), within: MapPoi.reach) ??
          (position: dropped, poi: null),
    );
    result.fold((_) {}, (pin) {
      final to = (position: pin.position, poi: pin.poi);
      if (from != null && from != to) {
        trip.history.recordAfter(PinMoveStep(pin: pinId, from: from, to: to));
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
