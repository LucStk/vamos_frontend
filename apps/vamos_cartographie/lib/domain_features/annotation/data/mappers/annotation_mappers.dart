// TODO(codegen): décommenter après avoir relancé build_runner sur les
// documents annotation_fields.graphql, annotation_mutations.graphql et
// annotation_queries.graphql.
//
// import 'package:latlong2/latlong.dart';
// import 'package:trip_application/trip_application.dart';
// import 'package:domain_core/domain_core.dart';
// import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
// import 'package:vamos_cartographie/domain_features/annotation/data/graphql/__generated__/annotation_fields.data.gql.dart';
//
// extension GAnnotationDetailsMapper on GAnnotationDetails {
//   MapAnnotation toDomain() {
//     final AnnotationGeometry geo;
//     if (point != null) {
//       geo = PointAnnotation(point!.toLatLng());
//     } else if (line != null) {
//       geo = LineAnnotation(line!.map((p) => p.toLatLng()).toList());
//     } else {
//       throw StateError('annotation has neither point nor line');
//     }
//     return MapAnnotation(
//       id: MapAnnotationId(id),
//       annotationType: _parseType(annotationType),
//       geometry: geo,
//       description: description,
//       creatorId: Id(creatorId),
//       tripId: tripId != null ? TripId(tripId!) : null,
//     );
//   }
//
//   static AnnotationType _parseType(String raw) => switch (raw) {
//     'UNDOCUMENTED_PATH' => AnnotationType.undocumentedPath,
//     'IMPASSABLE' => AnnotationType.impassable,
//     'HAZARD' => AnnotationType.hazard,
//     'SCENIC' => AnnotationType.scenic,
//     _ => AnnotationType.hazard,
//   };
// }
