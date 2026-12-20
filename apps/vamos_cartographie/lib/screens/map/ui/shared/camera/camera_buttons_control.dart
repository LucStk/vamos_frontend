import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/control_icon.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/map_control_button_shell.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

// @Dependencies([mapCamera])
class CameraButtonsControl extends ConsumerWidget {
  const CameraButtonsControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final camera = ref.watch(mapCameraProvider);

    return Column(
      children: [
        MapControlButton(
          icon: ControlIcon(icon: CupertinoIcons.add),
          tooltip: context.l10n.zoomIn,
          onPressed: () => camera.zoomIn(),
        ),
        const SizedBox(height: 6),
        MapControlButton(
          icon: ControlIcon(icon: CupertinoIcons.minus),
          tooltip: context.l10n.zoomOut,
          onPressed: () => camera.zoomOut(),
        ),
        const SizedBox(height: 6),
        StreamBuilder<double>(
          stream: camera.rotationStream,
          initialData: camera.rotation,
          builder: (context, snapshot) {
            final rotation = snapshot.data ?? 0;
            if (rotation == 0) return const SizedBox.shrink();
            return IconButton(
              icon: Transform.rotate(
                angle: rotation * (3.14159 / 180),
                child: const Icon(CupertinoIcons.location_north_fill),
              ),
              onPressed: () => camera.rotateTo(0),
            );
          },
        ),
      ],
    );
  }
}
