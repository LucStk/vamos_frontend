import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/ui_kit/views/anchored_popup.dart';

/// Un menu posé sur un point de la carte, au-dessus de la goutte qui le
/// marque, et toujours entier dans l'écran ([AnchoredPopup]). Il suit son point si la carte bouge sans qu'on la touche
/// (molette), ou si le point lui-même bouge (curseur glissé).
///
/// À placer dans un `Stack` qui couvre la carte : il s'y positionne.
class MapPointMenu extends ConsumerWidget {
  const MapPointMenu({
    super.key,
    required this.at,
    required this.actions,
    this.title,
    this.description,
  });

  /// Le point désigné, pointe de la goutte.
  final WorldOffset at;

  /// Ce que désigne le menu, en tête ; null : rien à en dire.
  final String? title;

  /// Ce qu'on en sait, sous le titre ; null : rien.
  final String? description;

  /// Des [MapMenuAction], ou ce qui en déplie.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final camera = ref.watch(mapCameraProvider);

    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, child) =>
          AnchoredPopup(anchor: mapPinRect(camera, at), child: child!),
      child: _Card(title: title, description: description, actions: actions),
    );
  }
}

/// La goutte (curseur, point pressé, position : même taille) dont la pointe est
/// en [at], de sa pointe au haut de sa tête : un pop-up ne la recouvre pas.
Rect mapPinRect(FlutterMapCamera camera, WorldOffset at) {
  final tip = camera.worldToScreen(at).value;
  return Rect.fromLTRB(tip.dx, tip.dy - 28, tip.dx, tip.dy);
}

/// Une ligne du menu. Sans [onTap], elle est grisée : l'action est annoncée,
/// pas encore possible.
class MapMenuAction extends StatelessWidget {
  const MapMenuAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final disabled = theme.colorScheme.onSurface.withValues(alpha: 0.38);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(
              icon,
              size: 20,
              color: enabled ? theme.colorScheme.primary : disabled,
            ),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: enabled ? null : disabled,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.description,
    required this.actions,
  });

  final String? title;
  final String? description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;
    final description = this.description;

    return Material(
      elevation: 6,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (description != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: Text(description, style: theme.textTheme.bodySmall),
                  ),
                ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
