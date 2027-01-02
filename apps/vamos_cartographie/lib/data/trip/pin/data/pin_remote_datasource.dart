import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/data/trip/pin/data/graphql/__generated__/pin_fields.data.gql.dart';
import 'package:vamos_cartographie/data/trip/pin/data/graphql/__generated__/pin_mutations.req.gql.dart';
import 'package:vamos_cartographie/data/trip/pin/data/graphql/__generated__/pin_mutations.var.gql.dart';
import 'package:vamos_cartographie/data/trip/pin/data/mappers/pin_mappers.dart';
import 'package:vamos_cartographie/data/trip/waypoint/data/mappers/waypoint_enum_mapper.dart';

/// Datasource distant des pins : types GQL bruts, que le repository convertit
/// en modèles du domaine.
class PinRemoteDatasource {
  PinRemoteDatasource(this.ferryClient);

  final Client ferryClient;

  Future<GPinDetails> createPin({
    required TripId tripId,
    required PinPlace place,
    required String title,
  }) async {
    final data = await ferryClient.execute(
      GCreatePinReq(
        vars: GCreatePinVars(
          tripId: tripId.value,
          latLng: GLatLngInput(
            lat: place.position.latitude,
            lng: place.position.longitude,
          ),
          title: title,
          poi: Value.present(place.poi?.toGQL()),
        ),
      ),
    );
    return data.createPin;
  }

  Future<GPinDetails> movePin({
    required PinId id,
    required PinPlace place,
  }) async {
    final data = await ferryClient.execute(
      GUpdatePinReq(
        vars: GUpdatePinVars(
          id: id.value,
          location: Value.present(
            GLatLngInput(
              lat: place.position.latitude,
              lng: place.position.longitude,
            ),
          ),
          poi: Value.present(place.poi?.toGQL()),
        ),
      ),
    );
    return data.updatePin;
  }

  Future<GPinDetails> editPin({
    required PinId id,
    required String title,
    required String description,
    required WaypointKind? kind,
  }) async {
    final data = await ferryClient.execute(
      GUpdatePinReq(
        vars: GUpdatePinVars(
          id: id.value,
          title: Value.present(title),
          description: Value.present(description),
          kind: Value.present(kind?.toGQL()),
        ),
      ),
    );
    return data.updatePin;
  }

  Future<bool> deletePin(PinId id) async {
    final data = await ferryClient.execute(
      GDeletePinReq(vars: GDeletePinVars(id: id.value)),
    );
    return data.deletePin;
  }

  Future<void> pinToWaypoint(PinId id) async {
    await ferryClient.execute(
      GPinToWaypointReq(vars: GPinToWaypointVars(id: id.value)),
    );
  }

  Future<GPinDetails> waypointToPin(WaypointId id) async {
    final data = await ferryClient.execute(
      GWaypointToPinReq(vars: GWaypointToPinVars(id: id.value)),
    );
    return data.waypointToPin;
  }
}
