/// Recalage, côté client, d'un tracé à main levée sur le réseau routier des
/// tuiles vectorielles z14 (schéma OpenMapTiles). Voir le README.
library;

export 'src/geo/local_projection.dart';
export 'src/geo/tile_math.dart';
export 'src/graph/road_graph.dart'
    show EdgeProjection, RoadGraph, RoadGraphBuilder, projectOnSegment;
export 'src/graph/road_profile.dart';
export 'src/graph/tile_roads.dart';
export 'src/match_job.dart';
export 'src/matching/hmm_matcher.dart'
    show HmmMatcher, MatchedChain, SketchSample, cleanPath, simplifyPolyline;
export 'src/matching/match_params.dart';
export 'src/matching/match_result.dart';
export 'src/mvt/mvt_decoder.dart';
export 'src/mvt/protobuf_reader.dart' show ProtobufReader, zigZagDecode;
