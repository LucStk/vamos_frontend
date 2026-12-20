import 'package:domain_core/domain_core.dart';

import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/mobility_runs.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch_trace/sketch_segment_item.dart';

part 'sketch_trace_item_provider.g.dart';

/// Le tracé en cours, une portion par mobilité et par provenance.
///
/// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
/// trait entier prendrait la couleur de la dernière choisie et on ne verrait
/// plus ce qui a été dessiné à vélo ou en train. La provenance coupe de même :
/// ce qui a été recalé sur une voie ne se dessine pas comme ce qui est resté à
/// main levée. Ce sont les mêmes portions que celles qui seront gardées.
@Riverpod(keepAlive: true)
List<SketchSegmentItem> sketchTraceItems(
  Ref ref,
  bool pending,
  MapCameraReader camera,
) {
  final draft = ref.watch(currentSketchEditorProvider).draft;
  if (draft == null) return const [];

  return [
    for (final (line, mobility, source) in styledRuns(
      draft.points,
      [for (final s in draft.mobilities) (s.startIndex, s.value)],
      [for (final s in draft.sources) (s.startIndex, s.value)],
    ))
      SketchSegmentItem(
        object: MapSketchSegment(),
        worldSegments: projectLine<WorldOffset>(line, (w) => w),
        pending: pending,
        mobility: mobility,
        source: source,
      ),
  ];
}
