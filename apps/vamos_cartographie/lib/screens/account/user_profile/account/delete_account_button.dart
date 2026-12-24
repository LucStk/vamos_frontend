import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';

/// Efface le compte et toutes ses données, après confirmation. Google Play
/// l'exige de toute app où l'on peut créer un compte.
class DeleteAccountButton extends ConsumerStatefulWidget {
  const DeleteAccountButton({super.key});

  @override
  ConsumerState<DeleteAccountButton> createState() =>
      _DeleteAccountButtonState();
}

class _DeleteAccountButtonState extends ConsumerState<DeleteAccountButton> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _deleting ? null : _delete,
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      icon: _deleting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.delete_forever_outlined, size: 18),
      label: Text(context.l10n.deleteAccount),
    );
  }

  Future<void> _delete() async {
    // Lus avant l'attente : après, ce widget peut avoir quitté l'écran.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context);
    final l10n = context.l10n;

    if (!await _confirm() || !mounted) return;

    setState(() => _deleting = true);
    final result = await container
        .read(userProfileRepositoryProvider)
        .deleteAccount();
    if (mounted) setState(() => _deleting = false);

    await result.fold(
      (failure) async => messenger.showSnackBar(
        SnackBar(content: Text(l10n.failure(failure))),
      ),
      (_) async {
        // Quitter la page protégée avant que la session ne disparaisse, comme
        // à la déconnexion.
        router.go('/');
        await container.read(authControllerProvider.notifier).signOut();
        messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
      },
    );
  }

  Future<bool> _confirm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteAccountTitle),
        content: Text(context.l10n.deleteAccountMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(context.l10n.deleteAccountConfirm),
          ),
        ],
      ),
    );
    return confirmed == true;
  }
}
