import 'package:map_canvas/map_canvas.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/map/engine/sketch_engine.dart';
import 'package:vamos_cartographie/map/objects/pencil/pencil_anchor_item.dart';
import 'package:vamos_cartographie/map/objects/pencil/pencil_item.dart';

part 'pencil_item_provider.g.dart';

@Riverpod(keepAlive: true)
SceneItem? pencilItem(Ref ref, MapCameraReader camera) {
  final draft = ref.watch(currentSketchProvider).draft;
  final pencilPosition = draft?.tip;
  if (pencilPosition == null) return null;
  if (draft?.endAnchor != null) {
    return PencilAnchoreItem(worldPosition: pencilPosition);
  }
  return PencilItem(worldPosition: pencilPosition);
}
