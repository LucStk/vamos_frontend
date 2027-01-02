import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/data/trip/pin/data/graphql/__generated__/pin_fields.data.gql.dart';
import 'package:vamos_cartographie/data/trip/waypoint/data/mappers/waypoint_enum_mapper.dart';

extension PinPoiMapper on PinPoi {
  GPinPoiInput toGQL() =>
      GPinPoiInput(id: id, category: category, name: Value.present(name));
}

extension GPinFieldsMapper on GPinDetails {
  PinRemoteModel toDomain() => PinRemoteModel(
    id: PinId(id),
    title: title,
    description: description,
    kind: kind?.toDomain(),
    position: location.toLatLng(),
    layer: layer,
    poi: switch (poi) {
      null => null,
      final p => (id: p.id, category: p.category, name: p.name),
    },
  );
}
