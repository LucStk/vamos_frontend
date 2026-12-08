import 'package:domain_core/domain_core.dart';
// `Overlay` est ici celui du moteur (la surcouche d'un mode), pas le widget.
import 'package:material_ui/material_ui.dart' hide Overlay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/auth_providers.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

/// Le point du menu de l'explorateur, quand il est ouvert : un menu sur la
/// carte vide, ouvert par un appui long ou un clic droit
/// ([ExploreMode.onLongPress]).
WorldOffset? explorePointMenuAt(Overlay? overlay) =>
    overlay is TapMenu && overlay.object == null ? overlay.position : null;

/// Le menu d'un point de la carte, posé au-dessus de la goutte qui le
/// marque. Il suit son point si la carte bouge sans qu'on la touche (molette).
class ExplorePointMenu extends ConsumerWidget {
  const ExplorePointMenu({super.key});

  /// Hauteur réservée à la goutte, de sa pointe au haut de sa tête, plus un
  /// peu d'air : le menu ne la recouvre pas.
  static const _pinClearance = 36.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = explorePointMenuAt(ref.watch(modeOverlayProvider));
    if (point == null) return const SizedBox.shrink();

    final camera = ref.watch(mapCameraProvider);

    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, child) {
        final at = camera.worldToScreen(point).value;
        return Positioned(
          left: at.dx,
          top: at.dy - _pinClearance,
          // Centré sur le point, posé au-dessus de lui.
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: child,
          ),
        );
      },
      child: _Menu(
        actions: [
          _Action(
            icon: Icons.flag_outlined,
            label: 'Commencer un voyage ici',
            onTap: () => _startTrip(context, ref, point),
          ),
        ],
      ),
    );
  }

  /// Un visiteur apprend qu'il lui faut un compte, au lieu de lancer une
  /// création que le serveur refuserait.
  void _startTrip(BuildContext context, WidgetRef ref, WorldOffset point) {
    if (ref.read(currentUserIdProvider) == null) {
      ref.read(appModeMachineProvider.notifier).dismissOverlay();
      showSignInRequiredDialog(context, action: 'commencer un voyage');
      return;
    }
    ref.applyTransition(ExploreMode.startTripAt(point));
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 6,
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: actions,
      ),
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            Text(label, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}
