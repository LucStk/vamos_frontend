// features/map/presentation/screens/map_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/data/discovery/discovery/trip_discovery_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_lifecycle.dart';
import 'package:vamos_cartographie/screens/map/camera/camera_director_provider.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/map_gesture_bridge.dart';
import 'package:vamos_cartographie/screens/map/engine/map_gesture_handler.dart';
import 'package:vamos_cartographie/screens/map/modes/mode_ui.dart';

import 'package:vamos_cartographie/screens/map/scene/map_scene.dart';

@Dependencies([mapScene, MapGestureHandlerNotifier, mapCamera, cameraDirector])
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with TickerProviderStateMixin, MapCameraLifecycle {
  @override
  Widget build(BuildContext context) {
    final discovering = ref.watch(
      tripDiscoveryProvider.select((s) => s.loading),
    );
    // Adaptez à votre façon d'accéder au CameraDirector
    // (il est peut-être déjà exposé par le mixin MapCameraLifecycle).
    final director = ref.read(cameraDirectorProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          director.updateViewport(constraints.biggest);

          return Stack(
            children: [
              MapGestureBridge(),
              // L'interface a sa propre couche : une animation d'un bouton ne
              // repeint pas tout l'écran, et ce qui s'anime ailleurs (la barre
              // de chargement) ne la repeint pas.
              const RepaintBoundary(child: ModeUi()),

              if (discovering)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  // Animée à chaque frame : isolée du reste.
                  child: SafeArea(
                    child: RepaintBoundary(child: LinearProgressIndicator()),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
