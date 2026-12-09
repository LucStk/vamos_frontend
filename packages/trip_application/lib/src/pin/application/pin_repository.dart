import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/trip/domain/trip.dart';

abstract class PinRepository {
  Future<Either<Failure, PinRemoteModel>> createPin({
    required TripId tripId,
    required LatLng latLng,
    String title = '',
  });

  /// Déplace le pin [id] en [latLng].
  Future<Either<Failure, PinRemoteModel>> movePin({
    required PinId id,
    required LatLng latLng,
  });

  Future<Either<Failure, void>> deletePin(PinId id);
}
