import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/core/domain/domain.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/user_profile/providers/follow_providers.dart';
import 'package:vamos_cartographie/domain_features/user_profile/providers/follow_state.dart';
import 'package:vamos_cartographie/ui_kit/inputs/options_menu_button.dart';
import 'package:vamos_cartographie/ui_kit/ui_kit.dart';

/// Suit-on [profile], ou non ? Null quand la question ne se pose pas : un
/// visiteur (suivre demande un compte), son propre profil, ou la liste des
/// abonnements pas encore chargée — on ne saurait pas dans quel sens aller.
///
/// À interroger avant de montrer une commande : un menu dont la seule entrée
/// se cache est un menu vide.
bool? watchFollowing(WidgetRef ref, UserProfile profile) {
  final me = ref.watch(currentUserIdProvider);
  if (me == null || me == profile.id) return null;
  return ref.watch(isFollowingProvider(profile.id)).value;
}

/// Suit ou arrête de suivre [profile], en demandant confirmation avant de ne
/// plus suivre.
///
/// La liste des abonnements est mise à jour de façon optimiste : l'étiquette
/// change donc tout de suite, et un échec se dit par une notification.
Future<void> toggleFollow(
  BuildContext context,
  WidgetRef ref,
  UserProfile profile, {
  required bool following,
}) async {
  final me = ref.read(currentUserIdProvider);
  if (me == null) return;

  if (following) {
    final confirmed = await AskConfirmDialog.show(
      context,
      'Ne plus suivre ${profile.profileName} ?',
    );
    // Page quittée pendant la question : ne touche plus à rien.
    if (confirmed != true || !context.mounted) return;
  }

  final notifier = ref.read(userFollowingProvider(me).notifier);
  // Lu avant l'appel réseau : le bouton peut avoir disparu après.
  final notifications = ref.read(notificationQueueProvider.notifier);
  try {
    following
        ? await notifier.unfollow(profile.id)
        : await notifier.follow(profile);
  } catch (_) {
    notifications.show(
      message: following
          ? 'Impossible de ne plus suivre ${profile.profileName}.'
          : 'Impossible de suivre ${profile.profileName}.',
      type: NotificationType.error,
    );
  }
}

/// « Suivre » / « Suivi », avec confirmation avant de ne plus suivre.
///
/// Absent quand [watchFollowing] ne sait pas quoi proposer.
class FollowButton extends ConsumerWidget {
  const FollowButton({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final following = watchFollowing(ref, profile);
    if (following == null) return const SizedBox.shrink();

    void onPressed() =>
        toggleFollow(context, ref, profile, following: following);

    return following
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Suivi'),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.person_add_alt, size: 18),
            label: const Text('Suivre'),
          );
  }
}

/// La même chose dans un menu d'options : l'entrée « Suivre » / « Ne plus
/// suivre » de la capsule d'un auteur.
///
/// [following] se lit avec [watchFollowing] dans le `build` de l'appelant, et
/// non ici : l'entrée n'est construite qu'à l'ouverture du menu, où un
/// `ref.watch` n'aurait rien à quoi se raccrocher.
PopupMenuEntry<void> followMenuItem(
  BuildContext context,
  WidgetRef ref,
  UserProfile profile, {
  required bool following,
}) => optionsMenuItem(
  icon: following ? Icons.person_remove_outlined : Icons.person_add_alt,
  label: following ? 'Ne plus suivre' : 'Suivre',
  onTap: () => toggleFollow(context, ref, profile, following: following),
);
