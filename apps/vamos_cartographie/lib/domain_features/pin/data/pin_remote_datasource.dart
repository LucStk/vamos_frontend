import 'package:ferry/ferry.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_fields.data.gql.dart';
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_mutations.req.gql.dart';
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_mutations.var.gql.dart';

/// Datasource distant des pins : types GQL bruts, que le repository convertit
/// en modèles du domaine.
class PinRemoteDatasource {
  PinRemoteDatasource(this.ferryClient);

  final Client ferryClient;

  Future<GPinDetails> createPin({
    required TripId tripId,
    required LatLng latLng,
    required String title,
  }) async {
    final data = await ferryClient.execute(
      GCreatePinReq(
        vars: GCreatePinVars(
          tripId: tripId.value,
          latLng: GLatLngInput(lat: latLng.latitude, lng: latLng.longitude),
          title: title,
        ),
      ),
    );
    return data.createPin;
  }
}
