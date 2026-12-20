import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/search_result_item.dart';

part 'search_result_item_provider.g.dart';

@Riverpod(keepAlive: true)
SearchResultItem? searchResultItem(Ref ref, MapCameraReader camera) {
  final searchResult = ref.watch(modeSlotProvider(searchResultMarkerSlot));

  if (searchResult != null) {
    return SearchResultItem(
      object: MapSearchResult(),
      worldPosition: searchResult.point,
      onRoute: searchResult.anchor != null,
    );
  }
  return null;
}
