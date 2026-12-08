import 'package:domain_core/domain_core.dart';
// `Overlay` est ici celui du moteur (la surcouche d'un mode), pas le widget.
import 'package:material_ui/material_ui.dart' hide Overlay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/auth_providers.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/place_origin/ui/trip_title_dialog.dart';

/// Ce sur quoi un menu de l'explorateur est ouvert.
enum ExploreMenuKind {
  /// Un point de la carte, pressé longuement ou d'un clic droit
  /// ([ExploreMode.onLongPress]).
  point,

  /// La position de l'utilisateur, touchée ([ExploreMode.onTap]).
  location,
}

/// Le menu de l'explorateur ouvert dans l'overlay du moteur : ce sur quoi il
/// porte, et son point. Null quand aucun ne l'est.
({ExploreMenuKind kind, WorldOffset at})? exploreMenuOf(Overlay? overlay) {
  if (overlay is! TapMenu) return null;
  final kind = switch (overlay.object) {
    null => ExploreMenuKind.point,
    MapLocalization() => ExploreMenuKind.location,
    _ => null,
  };
  return kind == null ? null : (kind: kind, at: overlay.position);
}

/// Les menus de l'explorateur, posés au-dessus de ce qu'ils désignent : la
/// goutte d'un point pressé, ou le marqueur de la position. Ils suivent leur
/// point si la carte bouge sans qu'on la touche (molette).
///
/// Chacun a ses propres actions : ce qu'on fait de sa position n'est pas
/// forcément ce qu'on fait d'un point quelconque.
class ExploreMenu extends ConsumerWidget {
  const ExploreMenu({super.key});

  /// Hauteur réservée à la goutte (le point pressé comme la position sont
  /// marqués par une goutte de même taille), de sa pointe au haut de sa
  /// tête, plus un peu d'air : le menu ne la recouvre pas.
  static const _pinClearance = 36.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = exploreMenuOf(ref.watch(modeOverlayProvider));
    if (menu == null) return const SizedBox.shrink();
    final at = menu.at;

    final actions = switch (menu.kind) {
      ExploreMenuKind.point => [
        _Action(
          icon: Icons.flag_outlined,
          label: 'Commencer un voyage ici',
          onTap: () => _startTrip(context, ref, at),
        ),
      ],
      ExploreMenuKind.location => [
        _Action(
          icon: Icons.flag_outlined,
          label: 'Commencer un voyage ici',
          onTap: () => _startTrip(context, ref, at),
        ),
      ],
    };
    final title = switch (menu.kind) {
      ExploreMenuKind.point => null,
      ExploreMenuKind.location => 'Votre position',
    };

    final camera = ref.watch(mapCameraProvider);

    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, child) {
        final screen = camera.worldToScreen(at).value;
        return Positioned(
          left: screen.dx,
          top: screen.dy - _pinClearance,
          // Centré sur le point, posé au-dessus de lui.
          child: FractionalTranslation(
            translation: const Offset(-0.5, -1),
            child: child,
          ),
        );
      },
      child: _Menu(title: title, actions: actions),
    );
  }

  /// Demande le titre, puis crée le voyage sur [point] et l'ouvre. Le menu se
  /// referme d'abord : refermer le dialog n'en laisse rien, et le voyage
  /// n'est pas créé.
  ///
  /// Un visiteur apprend qu'il lui faut un compte, au lieu de lancer une
  /// création que le serveur refuserait.
  Future<void> _startTrip(
    BuildContext context,
    WidgetRef ref,
    WorldOffset point,
  ) async {
    ref.read(appModeMachineProvider.notifier).dismissOverlay();
    if (ref.read(currentUserIdProvider) == null) {
      await showSignInRequiredDialog(context, action: 'commencer un voyage');
      return;
    }
    final title = await showTripTitleDialog(context);
    if (title == null || !context.mounted) return;
    ref.applyTransition(ExploreMode.createTripAt(point, title: title));
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.title, required this.actions});

  /// Ce que désigne le menu, en tête ; null : rien à en dire.
  final String? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;

    return Material(
      elevation: 6,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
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
            ...actions,
          ],
        ),
      ),
    );
  }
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
