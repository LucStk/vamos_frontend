import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';

typedef Layer = List<SceneItem> Function(Ref ref, MapCameraReader cam);
