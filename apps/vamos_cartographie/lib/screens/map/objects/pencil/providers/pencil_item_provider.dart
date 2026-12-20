import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/objects/pencil/pencil_anchor_item.dart';
import 'package:vamos_cartographie/screens/map/objects/pencil/pencil_item.dart';

part 'pencil_item_provider.g.dart';

@Riverpod(keepAlive: true)
SceneItem? pencilItem(Ref ref, MapCameraReader camera) {
  final draft = ref.watch(currentSketchEditorProvider).draft;
  final pencilPosition = draft?.tip;
  if (pencilPosition == null) return null;
  if (draft?.endAnchor != null) {
    return PencilAnchoreItem(worldPosition: pencilPosition);
  }
  return PencilItem(worldPosition: pencilPosition);
}
