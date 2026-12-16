import 'package:map_canvas/map_canvas.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/domain_features/geosearch/injection/poi_layer_provider.dart';
import 'package:vamos_cartographie/domain_features/geosearch/presentation/poi_category_display.dart';
import 'package:vamos_cartographie/map/objects/poi/poi_item.dart';

part 'poi_items.g.dart';

/// Les points d'intérêt chargés pour la vue (exploration).
@Riverpod(keepAlive: true)
List<PoiItem> poiItems(Ref ref, MapCameraReader camera) {
  final points = ref.watch(poiLayerProvider.select((s) => s.points));

  return [
    for (final p in points)
      PoiItem(
        object: MapPoi(
          id: p.id,
          position: camera.latLngToWorldOffset(p.position),
        ),
        color: p.category.display.color,
        glyph: IconGlyph(p.category.display.svgPath),
      ),
  ];
}
