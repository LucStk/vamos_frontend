import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/domain_features/pin/data/mappers/pin_mappers.dart';
import 'package:vamos_cartographie/domain_features/pin/data/pin_remote_datasource.dart';

class PinRepositoryImpl extends PinRepository {
  PinRepositoryImpl(this.remote);

  final PinRemoteDatasource remote;

  @override
  Future<Either<Failure, PinRemoteModel>> createPin({
    required TripId tripId,
    required LatLng latLng,
    String title = '',
  }) {
    return guard(() async {
      final gqlResult = await remote.createPin(
        tripId: tripId,
        latLng: latLng,
        title: title,
      );
      return gqlResult.toDomain();
    });
  }

  @override
  Future<Either<Failure, PinRemoteModel>> movePin({
    required PinId id,
    required LatLng latLng,
  }) => guard(() async {
    final gqlResult = await remote.movePin(id: id, latLng: latLng);
    return gqlResult.toDomain();
  });

  @override
  Future<Either<Failure, PinRemoteModel>> editPin({
    required PinId id,
    required String title,
    required String description,
    required WaypointKind? kind,
  }) => guard(() async {
    final gqlResult = await remote.editPin(
      id: id,
      title: title,
      description: description,
      kind: kind,
    );
    return gqlResult.toDomain();
  });

  @override
  Future<Either<Failure, void>> deletePin(PinId id) =>
      guard(() => remote.deletePin(id));

  @override
  Future<Either<Failure, void>> pinToWaypoint(PinId id) =>
      guard(() => remote.pinToWaypoint(id));

  @override
  Future<Either<Failure, void>> waypointToPin(WaypointId id) =>
      guard(() => remote.waypointToPin(id));
}
