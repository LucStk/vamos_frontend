import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/domain_features/pin/data/graphql/__generated__/pin_fields.data.gql.dart';
import 'package:vamos_cartographie/domain_features/waypoint/data/mappers/waypoint_enum_mapper.dart';

extension GPinFieldsMapper on GPinDetails {
  PinRemoteModel toDomain() => PinRemoteModel(
    id: PinId(id),
    title: title,
    description: description,
    kind: kind?.toDomain(),
    position: location.toLatLng(),
    layer: layer,
  );
}
