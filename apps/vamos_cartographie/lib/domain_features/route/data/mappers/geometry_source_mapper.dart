// 2. De GraphQL (GMobilityType) VERS ton modèle local (MobilityType)
import 'package:vamos_cartographie/core/errors/mapping_failure.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:path_editor/path_editor.dart';

extension GGeometrySourceMapper on GGeometrySource {
  GeometrySource toGeometrySourceDomain() => switch (this) {
    GGeometrySource.COMPUTED => GeometrySource.computed,
    GGeometrySource.DRAWN => GeometrySource.drawn,
    GGeometrySource.MATCHED => GeometrySource.matched,
    GGeometrySource.GPS_RECORDED => GeometrySource.gpsRecorded,
    GGeometrySource.LINED => GeometrySource.lined,
    GGeometrySource.gUnknownEnumValue => throw MappingFailure.unknownEnumValue(
      "GeometrySource",
    ),
  };
}
