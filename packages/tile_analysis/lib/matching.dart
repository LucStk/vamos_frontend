/// Recalage, côté client, d'un tracé à main levée sur le réseau routier des
/// tuiles vectorielles z14 (schéma OpenMapTiles). Voir le README, section
/// Recalage.
library;

export 'src/geo/local_projection.dart';
export 'src/geo/tile_math.dart';
export 'src/matching/graph/road_graph.dart'
    show EdgeProjection, RoadGraph, RoadGraphBuilder, projectOnSegment;
export 'src/matching/graph/road_profile.dart';
export 'src/matching/graph/tile_roads.dart';
export 'src/matching/match_job.dart';
export 'src/matching/hmm_matcher.dart'
    show HmmMatcher, MatchedChain, SketchSample, cleanPath, simplifyPolyline;
export 'src/matching/match_params.dart';
export 'src/matching/match_result.dart';
export 'src/matching/mvt/mvt_decoder.dart';
export 'src/matching/mvt/protobuf_reader.dart'
    show ProtobufReader, zigZagDecode;
