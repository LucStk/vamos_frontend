import 'package:domain_core/domain_core.dart';

import 'package:map_engine/map_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/objects/shared/mobility_runs.dart';
import 'package:vamos_cartographie/map/objects/sketch_trace/sketch_segment_item.dart';

part 'sketch_trace_item_provider.g.dart';

/// Le tracé en cours, une portion par mobilité.
///
/// Le crayon peut changer de mobilité en pleine route : sans ce découpage, le
/// trait entier prendrait la couleur de la dernière choisie et on ne verrait
/// plus ce qui a été dessiné à vélo ou en train. Ce sont les mêmes portions que
/// celles qui seront gardées.
@Riverpod(keepAlive: true)
List<SketchSegmentItem> sketchTraceItems(
  Ref ref,
  bool pending,
  MapCameraReader camera,
) {
  final draft = ref.watch(modeSlotProvider(sketchDraftSlot));
  if (draft == null) return const [];

  return [
    for (final (line, mobility) in mobilityRuns(draft.points, [
      for (final s in draft.mobilities) (s.startIndex, s.value),
    ]))
      SketchSegmentItem(
        object: MapSketchSegment(),
        worldSegments: projectLine<WorldOffset>(line, (w) => w),
        pending: pending,
        mobility: mobility,
      ),
  ];
}
