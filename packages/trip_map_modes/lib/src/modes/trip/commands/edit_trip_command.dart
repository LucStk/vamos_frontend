import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';

sealed class EditTripCommand<R extends Object> extends Command<R> {
  const EditTripCommand();
}

final class DeleteRoute
    extends EditTripCommand<Either<Failure, EditRoutePayload>> {
  const DeleteRoute({required this.tripId});
  final TripId tripId;

  @override
  Future<Either<Failure, EditRoutePayload>> handle(AppCommandScope h) async {
    return await h.forTrip(tripId).routeEditor.deleteRoute(tripId: tripId);
  }
}
