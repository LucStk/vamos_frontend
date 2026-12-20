import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/search_result_item.dart';

part 'annotation_point_item_provider.g.dart';

/// Le curseur d'annotation : une goutte posée là où l'utilisateur a tapé
/// pour placer son annotation.
///
/// Réutilise [SearchResultItem] (même forme de goutte).
@Riverpod(keepAlive: true)
SearchResultItem? annotationPointItem(Ref ref, MapCameraReader camera) {
  final point = ref.watch(modeSlotProvider(annotationPointSlot));
  if (point == null) return null;
  return SearchResultItem(
    object: MapSearchResult(),
    worldPosition: point,
  );
}
