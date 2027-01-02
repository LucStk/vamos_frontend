import 'package:domain_core/domain_core.dart';

import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_paths.dart';
import 'package:vamos_cartographie/screens/map/objects/route_trace/providers/route_trace_item_provider.dart';
import 'package:vamos_cartographie/screens/map/scene/map_scene.dart';

part 'hit_test_engine.g.dart';

@Riverpod(keepAlive: true)
HitTester hitTester(Ref ref) => _SceneHitTester(ref);

class _SceneHitTester implements HitTester {
  _SceneHitTester(this._ref);
  final Ref _ref;

  @override
  HitObject? hitTest({
    required ScreenOffset offset,
    MapObject? exclude,
    bool dropTargetsOnly = false,
  }) {
    final scene = _ref.read(mapSceneProvider);
    final camera = _ref.read(mapCameraProvider);
    // La gomme en main : appuyer sur un tracé gardé saisit la gomme, et le
    // doigt frotte de là ; ailleurs, il déplace la carte. Elle ne se dépose
    // sur rien.
    if (!dropTargetsOnly && _ref.read(mapModeProvider) is SketchErasing) {
      final under = scene.hitTest(
        camera.screenToWorld(offset),
        camera.zoomScale,
      );
      return under?.object is MapSketchEdge || under?.object is MapSketchTip
          ? HitObject(
              object: const MapEraser(),
              point: camera.screenToWorld(offset),
            )
          : null;
    }
    final hit = scene.hitTest(
      camera.screenToWorld(offset),
      camera.zoomScale,
      exclude: exclude,
      dropTargetsOnly: dropTargetsOnly,
    );
    // Sans le crayon en main, glisser sur un tracé gardé déplace la carte :
    // on le touche, on ne le saisit pas.
    if (hit case HitObject(
      object: final MapSketchEdge edge,
      :final point,
      :final detail,
    ) when !dropTargetsOnly && _ref.read(mapModeProvider) is! SketchEdition) {
      return HitObject(object: edge.held, point: point, detail: detail);
    }
    return hit ?? _shownRouteAt(offset) ?? _networkPathAt(offset);
  }

  /// Le tracé de l'itinéraire choisi sous le doigt, en exploration seulement :
  /// ailleurs, il ne fait que guider.
  HitObject? _shownRouteAt(ScreenOffset offset) {
    if (_ref.read(mapModeProvider) is! ExploreMode) return null;
    final camera = _ref.read(mapCameraProvider);
    final trace = _ref.read(routeTraceItemProvider(camera));
    final point = camera.screenToWorld(offset);
    return trace != null && trace.isHitAt(point, camera.zoomScale)
        ? HitObject(object: trace.object, point: trace.hitPoint(point))
        : null;
  }

  /// Le chemin du réseau mis en avant sous le doigt. Un itinéraire d'abord,
  /// même un peu plus loin : lui a un nom.
  HitObject? _networkPathAt(ScreenOffset offset) {
    if (_ref.read(mapModeProvider) is! ExploreMode ||
        _ref.read(highlightedNetworkProvider) == null) {
      return null;
    }
    final tiles = _ref.read(mapTilesControllerProvider);
    for (final (layers, isItinerary) in const [
      (itineraryLayerIds, true),
      (plainPathLayerIds, false),
    ]) {
      if (drawnPathNear(tiles, offset.value, layers) case final at?) {
        return HitObject(
          object: MapNetworkPath(isItinerary: isItinerary),
          point: _ref.read(mapCameraProvider).screenToWorld(ScreenOffset(at)),
        );
      }
    }
    return null;
  }

  @override
  DragDetail? dragDetail(MapObject dragged, WorldOffset p) {
    final scene = _ref.read(mapSceneProvider);
    return scene.dragDetail(dragged, p);
  }
}
