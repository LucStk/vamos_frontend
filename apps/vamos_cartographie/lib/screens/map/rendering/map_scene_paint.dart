import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/sketch_magnet.dart';
import 'package:vamos_cartographie/screens/map/rendering/map_scene_painter.dart';
import 'package:vamos_cartographie/screens/map/rendering/visual_transitions.dart';
import 'package:vamos_cartographie/screens/map/scene/map_scene.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/camera/camera_transform_widget.dart';

/// Le voyage qui se charge n'est pas une attente du moteur : il n'y a pas
/// encore d'état à figer, et c'est le mode lui-même qui le dit.
bool _loadingTrip(Mode m) => m is TripLoadingMode && !m.failed;

class MapScenePaint extends ConsumerStatefulWidget {
  const MapScenePaint({super.key});

  @override
  ConsumerState<MapScenePaint> createState() => _MapScenePaintState();
}

class _MapScenePaintState extends ConsumerState<MapScenePaint>
    with SingleTickerProviderStateMixin {
  late final VisualTransitions _transitions;

  bool _generating = false;
  bool _reduceMotion = false;

  /// Un voyage se charge, un itinéraire se calcule, ou un trait se recale.
  bool _animates() =>
      _loadingTrip(ref.read(mapModeProvider)) ||
      ref.read(modeBusyProvider) ||
      ref.read(magnetWorkingProvider);

  /// La boucle ne tourne que pendant une génération, et seulement si
  /// l'utilisateur n'a pas demandé de réduire les animations.
  void _sync() => _transitions.looping = _generating && !_reduceMotion;

  @override
  void initState() {
    super.initState();
    _transitions = VisualTransitions(this)
      // Premier rendu : sans animation.
      ..setTargets(ref.read(mapSceneProvider).traits, animate: false);
    _generating = _animates();
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Appelé après initState, puis à chaque changement du réglage système.
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void dispose() {
    _transitions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      mapSceneProvider.select((s) => s.traits),
      (_, next) => _transitions.setTargets(next),
    );
    void animate(_, _) {
      _generating = _animates();
      _sync();
    }

    ref.listen(mapModeProvider.select(_loadingTrip), animate);
    ref.listen(modeBusyProvider, animate);
    ref.listen(magnetWorkingProvider, animate);

    final camera = ref.watch(mapCameraProvider);
    final items = ref.watch(mapSceneProvider.select((s) => s.items));

    return CameraTransform(
      // Seule la taille de la carte est suivie ici : le pan, le zoom et la
      // rotation sont gérés par CameraTransform, sans reconstruire la scène.
      child: ValueListenableBuilder<Size>(
        valueListenable: camera.sizeListenable,
        builder: (context, size, _) => SceneLayer(
          items: items,
          transitions: _transitions,
          zoomScale: camera.zoomScaleListenable,
          size: size,
        ),
      ),
    );
  }
}
