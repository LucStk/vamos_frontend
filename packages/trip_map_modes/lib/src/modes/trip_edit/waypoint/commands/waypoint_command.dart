import 'package:domain_core/domain_core.dart';

import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';

sealed class WaypointCommand<R extends Object> extends Command<R> {
  const WaypointCommand();
}

final class CreateWaypoint extends WaypointCommand<WaypointId> {
  const CreateWaypoint({required this.tripId, required this.position});
  final OffsetType position;
  final TripId tripId;

  @override
  Future<WaypointId?> handle(AppCommandScope h) {
    final latLng = switch (position) {
      WorldOffset d => h.camera.worldOffsetToLatLng(d),
      ScreenOffset d => h.camera.screenOffsetToLatLng(d),
    };
    return valueOrNull(
      h
          .forTrip(tripId)
          .waypointEditor
          .createBlankWaypoint(latLng)
          .then((r) => r.map((v) => v.id)), // Either<Failure, WaypointId>
    );
  }
}

final class PatchWaypointPosition extends WaypointCommand {
  const PatchWaypointPosition({
    required this.tripId,
    required this.waypointId,
    required this.position,
  });
  final OffsetType position;
  final TripId tripId;
  final WaypointId waypointId;

  @override
  Future<void> handle(AppCommandScope h) async {
    final latLng = switch (position) {
      WorldOffset d => h.camera.worldOffsetToLatLng(d),
      ScreenOffset d => h.camera.screenOffsetToLatLng(d),
    };
    return h
        .forTrip(tripId)
        .waypointEditor
        .patchWaypointPosition(waypointId, latLng);
  }
}

final class PatchWaypointAnchorPosition extends WaypointCommand {
  const PatchWaypointAnchorPosition({
    required this.tripId,
    required this.waypointId,
    required this.position,
  });
  final double position;
  final TripId tripId;
  final WaypointId waypointId;

  @override
  Future<void> handle(AppCommandScope h) async {
    return h
        .forTrip(tripId)
        .waypointEditor
        .patchWaypointAnchorPosition(waypointId, position);
  }
}

final class CommitWaypoint extends WaypointCommand<Done> {
  const CommitWaypoint({required this.tripId, required this.waypointId});
  final TripId tripId;
  final WaypointId waypointId;

  @override
  Future<Done?> handle(AppCommandScope h) async {
    final trip = h.forTrip(tripId);
    return done(() async {
      // Ce que le serveur connaissait avant le geste : Annuler y revient.
      final before = trip.waypointEditor.state.waypointStore
          .get(waypointId)
          ?.serverValue;
      final result = await trip.waypointEditor.commitWaypoint(waypointId);
      result.fold((_) {}, (after) {
        if (before != null) trip.history.recordWaypoint(before, after);
      });
      return result;
    });
  }
}

/// Renonce au déplacement posé du doigt : l'étape retrouve la position que le
/// serveur connaît. Rien n'était parti, il n'y a donc rien à défaire côté
/// serveur.
final class RollbackWaypoint extends WaypointCommand {
  const RollbackWaypoint({required this.tripId, required this.waypointId});
  final TripId tripId;
  final WaypointId waypointId;

  @override
  Future<void> handle(AppCommandScope h) async =>
      h.forTrip(tripId).waypointEditor.rollbackWaypoint(waypointId);
}

final class RemoveWaypoint extends WaypointCommand<Done> {
  const RemoveWaypoint({required this.tripId, required this.waypointId});
  final WaypointId waypointId;
  final TripId tripId;

  @override
  Future<Done?> handle(AppCommandScope h) =>
      done(() => h.forTrip(tripId).waypointEditor.deleteWaypoint(waypointId));
}
