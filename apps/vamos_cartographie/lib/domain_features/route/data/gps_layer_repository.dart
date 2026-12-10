import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';
import 'package:ferry/ferry.dart';
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/route/data/graphql/graphql.dart';

part 'gps_layer_repository.g.dart';

/// Un écart : où la trace quitte l'itinéraire, où elle le rejoint (null :
/// jamais), et la trace entre les deux.
typedef GpsDetour = ({LatLng start, LatLng? end, List<LatLng> points});

/// Une trace confrontée à l'itinéraire suivi. [itinerary] faux : le voyage
/// n'en suit pas, rien n'a été confronté. [reached] : jusqu'où la route peut
/// avancer, null si la trace ne l'a suivi nulle part.
typedef GpsConfrontation = ({
  String layerId,
  bool itinerary,
  LatLng? reached,
  List<GpsDetour> detours,
});

GpsConfrontation _of(GGpsConfrontationFields c) => (
  layerId: c.layerId,
  itinerary: c.itinerary,
  reached: c.reached?.toLatLng(),
  detours: [
    for (final d in c.detours)
      (
        start: d.start.toLatLng(),
        end: d.end?.toLatLng(),
        points: d.points.toDomain(),
      ),
  ],
);

/// Le calque de géolocalisation, au serveur : la trace devient un calque, se
/// confronte à l'itinéraire suivi, et ses écarts peuvent y entrer.
class GpsLayerRepository {
  GpsLayerRepository(this._client);

  final Client _client;

  Future<Either<Failure, GpsConfrontation>> record(
    TripId tripId,
    List<LatLng> points,
  ) => guard(() async {
    final data = await _client.execute(
      GRecordGpsLayerReq(
        vars: GRecordGpsLayerVars(
          tripId: tripId.value,
          points: points.toGQLInput(),
        ),
      ),
    );
    return _of(data.recordGpsLayer);
  });

  Future<Either<Failure, GpsConfrontation>> confront(
    TripId tripId,
    String layerId,
  ) => guard(() async {
    final data = await _client.execute(
      GGpsConfrontationReq(
        vars: GGpsConfrontationVars(tripId: tripId.value, layerId: layerId),
      ),
    );
    return _of(data.gpsConfrontation);
  });

  Future<Either<Failure, GpsConfrontation>> adopt(
    TripId tripId,
    String layerId,
    int index,
  ) => guard(() async {
    final data = await _client.execute(
      GAdoptGpsDetourReq(
        vars: GAdoptGpsDetourVars(
          tripId: tripId.value,
          layerId: layerId,
          index: index,
        ),
      ),
    );
    return _of(data.adoptGpsDetour);
  });
}

@Riverpod(keepAlive: true)
GpsLayerRepository gpsLayerRepository(Ref ref) =>
    GpsLayerRepository(ref.watch(clientProvider));
