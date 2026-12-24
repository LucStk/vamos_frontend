import 'package:material_ui/material_ui.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/screens/account/user_profile/follow_button.dart';

import 'package:vamos_cartographie/screens/account/user_profile/account/delete_account_button.dart';
import 'package:vamos_cartographie/screens/account/user_profile/account/profile_actions_section.dart';
import 'profile_header_view.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile, this.onEdit});

  final UserProfile profile;

  /// `null` = profil d'un autre utilisateur (lecture seule) :
  /// ni bouton de modification, ni actions du compte.
  final VoidCallback? onEdit;

  bool get _isEditable => onEdit != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450),
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Contenu de la carte
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Padding symétrique : réserve la place du bouton des
                    // deux côtés, donc le header reste parfaitement centré.
                    // Inutile s'il n'y a pas de bouton.
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: _isEditable ? 40 : 0,
                      ),
                      child: Center(child: ProfileHeader(profile: profile)),
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: colors.outlineVariant),
                    const SizedBox(height: 12),
                    Text(
                      profile.bio.isEmpty
                          ? context.l10n.bioEmpty
                          : profile.bio,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Mon profil : les actions du compte. Celui d'un autre :
                    // le suivre (le bouton s'efface pour un visiteur).
                    Align(
                      alignment: Alignment.center,
                      child: _isEditable
                          ? const Column(
                              children: [
                                ProfileActionsSection(),
                                SizedBox(height: 4),
                                DeleteAccountButton(),
                              ],
                            )
                          : FollowButton(profile: profile),
                    ),
                  ],
                ),
              ),

              // Bouton modifier par-dessus, hors du flux : il ne décale rien.
              if (_isEditable)
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    tooltip: context.l10n.editProfileTooltip,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
