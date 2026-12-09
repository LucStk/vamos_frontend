import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/application/pin_repository.dart';
import 'package:trip_application/src/pin/application/pin_store.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

mixin PinEditor on OptimisticRunner<PinStore> {
  PinRepository get pinRepo;
  TripId get tripId;

  /// Pose un pin en [latLng]. Il n'apparaît qu'une fois créé par le serveur,
  /// comme une étape : c'est le serveur qui lui donne son identifiant.
  Future<Either<Failure, PinRemoteModel>> createPin(LatLng latLng) async {
    return await run(
      onApply: (gs) => gs,
      remote: (_) => pinRepo.createPin(tripId: tripId, latLng: latLng),
      onSuccess: (gs, PinRemoteModel serverValue) => gs.insertPin(serverValue),
    );
  }

  /// Le pin suit le doigt, ici seulement : rien ne part au serveur avant
  /// [commitPin].
  void patchPinPosition(PinId id, LatLng latLng) {
    final next = state.patchPin(id, (p) => p.copyWith(position: latLng));
    if (next != null) state = next;
  }

  /// Où le serveur connaît le pin [id], null s'il ne le connaît pas.
  LatLng? serverPosition(PinId id) =>
      state.pinStore.get(id)?.serverValue?.position;

  /// Envoie au serveur la position où le pin a été lâché. Refusée, le pin
  /// revient où il était.
  Future<Either<Failure, PinRemoteModel>> commitPin(PinId id) => run(
    entityKey: id,
    onApply: (gs) => gs,
    remote: (_) => pinRepo.movePin(
      id: id,
      latLng: state.pinStore.getRequired(id).current.position,
    ),
    onSuccess: (gs, PinRemoteModel serverValue) => gs.setPin(serverValue),
    onError: (gs, _) => gs.rollbackPin(id),
  );

  /// Pose le pin [id] en [latLng], ici et au serveur : c'est ce qu'Annuler et
  /// Rétablir font d'un déplacement.
  Future<Either<Failure, PinRemoteModel>> movePin(PinId id, LatLng latLng) {
    patchPinPosition(id, latLng);
    return commitPin(id);
  }

  /// Supprime le pin [id].
  Future<Either<Failure, void>> deletePin(PinId id) => run(
    entityKey: id,
    onApply: (gs) => gs,
    remote: (_) => pinRepo.deletePin(id),
    onSuccess: (gs, _) => gs.removePin(id),
  );
}
