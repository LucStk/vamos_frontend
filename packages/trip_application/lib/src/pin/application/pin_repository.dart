import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/trip/domain/trip.dart';
import 'package:trip_application/src/waypoint/domain/waypoint_model.dart';
import 'package:trip_application/src/waypoint/domain/waypoint_kind.dart';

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

  /// Donne au pin [id] ce titre, cette description et cette nature.
  Future<Either<Failure, PinRemoteModel>> editPin({
    required PinId id,
    required String title,
    required String description,
    required WaypointKind? kind,
  });

  Future<Either<Failure, void>> deletePin(PinId id);

  /// Le pin [id] devient une étape de la route, même id, même contenu.
  Future<Either<Failure, void>> pinToWaypoint(PinId id);

  /// L'étape [id] quitte la route et redevient un pin, même id, même
  /// contenu. Refusé si elle a une nuitée.
  Future<Either<Failure, void>> waypointToPin(WaypointId id);
}
