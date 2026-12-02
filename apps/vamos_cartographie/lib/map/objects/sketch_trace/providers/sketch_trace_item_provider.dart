import 'package:domain_core/domain_core.dart';

import 'package:map_engine/map_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/objects/sketch_trace/sketch_segment_item.dart';

part 'sketch_trace_item_provider.g.dart';

@Riverpod(keepAlive: true)
SketchSegmentItem? sketchTraceItem(
  Ref ref,
  bool pending,
  MapCameraReader camera,
) {
  final draft = ref.watch(modeSlotProvider(sketchDraftSlot));
  if (draft == null) return null;
  return SketchSegmentItem(
    object: MapSketchSegment(),
    worldSegments: projectLine<WorldOffset>(draft.points, (w) => w),
    pending: pending,
    // Le tracé prend la couleur de la mobilité choisie : la même qu'il gardera
    // une fois rangé parmi les plans.
    mobility: ref.watch(sketchMobilityTypeProvider),
  );
}
