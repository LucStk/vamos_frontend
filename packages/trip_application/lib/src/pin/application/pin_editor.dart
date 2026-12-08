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
}
