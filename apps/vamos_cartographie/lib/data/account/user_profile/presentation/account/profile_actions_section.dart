import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class ProfileActionsSection extends ConsumerWidget {
  const ProfileActionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return FilledButton.tonalIcon(
      onPressed: isLoading ? null : () => _signOut(context, ref),
      style: FilledButton.styleFrom(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      icon: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.logout, size: 18),
      label: Text(context.l10n.signOut),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context);
    final l10n = context.l10n;

    // Quitter la page protégée AVANT que la session ne disparaisse,
    // pour que le garde `redirect` n'ait pas à s'en mêler.
    router.go('/');

    await container.read(authControllerProvider.notifier).signOut();

    if (container.read(authControllerProvider).hasError) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.signOutFailed)),
      );
      return;
    }

    router.go('/');
  }
}
