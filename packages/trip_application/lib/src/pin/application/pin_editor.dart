import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/application/pin_repository.dart';
import 'package:trip_application/src/pin/application/pin_store.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/trip/domain/trip.dart';
import 'package:trip_application/src/waypoint/domain/waypoint_kind.dart';

mixin PinEditor on OptimisticRunner<PinStore> {
  PinRepository get pinRepo;
  TripId get tripId;

  /// Pose un pin en [place], nommé [title]. Il n'apparaît qu'une fois créé par le serveur,
  /// comme une étape : c'est le serveur qui lui donne son identifiant.
  Future<Either<Failure, PinRemoteModel>> createPin(
    PinPlace place, {
    String title = '',
  }) async {
    return await run(
      onApply: (gs) => gs,
      remote: (_) => pinRepo.createPin(
        tripId: tripId,
        place: place,
        title: title,
      ),
      onSuccess: (gs, PinRemoteModel serverValue) => gs.insertPin(serverValue),
    );
  }

  /// Le pin suit le doigt, ici seulement : rien ne part au serveur avant
  /// [movePin].
  void patchPinPosition(PinId id, LatLng latLng) {
    final next = state.patchPin(id, (p) => p.copyWith(position: latLng));
    if (next != null) state = next;
  }

  /// Où est le pin [id] à l'écran, null s'il n'existe plus.
  LatLng? currentPosition(PinId id) => state.pinStore.get(id)?.current.position;

  /// Où le serveur connaît le pin [id], null s'il ne le connaît pas.
  PinPlace? serverPlace(PinId id) =>
      switch (state.pinStore.get(id)?.serverValue) {
        null => null,
        final pin => (position: pin.position, poi: pin.poi),
      };

  /// Pose le pin [id] en [place], ici et au serveur : au lâcher, et quand
  /// Annuler ou Rétablir refont un déplacement. Refusé, le pin revient où il
  /// était.
  Future<Either<Failure, PinRemoteModel>> movePin(PinId id, PinPlace place) =>
      run(
        entityKey: id,
        onApply: (gs) =>
            gs.patchPin(
              id,
              (p) => p.copyWith(position: place.position, poi: () => place.poi),
            ) ??
            gs,
        remote: (_) => pinRepo.movePin(id: id, place: place),
        onSuccess: (gs, PinRemoteModel serverValue) => gs.setPin(serverValue),
        onError: (gs, _) => gs.rollbackPin(id),
      );

  /// Donne au pin [id] ce titre, cette description et cette nature : tout de
  /// suite à l'écran, puis au serveur. Refusé, le pin revient comme avant.
  Future<Either<Failure, PinRemoteModel>> editPin(
    PinId id, {
    required String title,
    required String description,
    required WaypointKind? kind,
  }) => run(
    entityKey: id,
    onApply: (gs) =>
        gs.patchPin(
          id,
          (p) => p.copyWith(
            title: title,
            description: description,
            kind: () => kind,
          ),
        ) ??
        gs,
    remote: (_) => pinRepo.editPin(
      id: id,
      title: title,
      description: description,
      kind: kind,
    ),
    onSuccess: (gs, PinRemoteModel serverValue) => gs.setPin(serverValue),
    onError: (gs, _) => gs.rollbackPin(id),
  );

  /// Supprime le pin [id].
  Future<Either<Failure, void>> deletePin(PinId id) => run(
    entityKey: id,
    onApply: (gs) => gs,
    remote: (_) => pinRepo.deletePin(id),
    onSuccess: (gs, _) => gs.removePin(id),
  );
}
