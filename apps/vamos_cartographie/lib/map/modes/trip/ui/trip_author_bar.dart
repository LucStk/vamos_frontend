import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/user_profile/presentation/follow_button.dart';
import 'package:vamos_cartographie/domain_features/user_profile/providers/profile_store.dart';
import 'package:vamos_cartographie/map/ui/chrome/profile_capsule.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';

/// Qui a créé le voyage qu'on regarde : sa capsule, en haut à droite. Elle
/// s'ouvre sur son profil, et son menu propose de le suivre.
///
/// À n'afficher que pour le voyage de quelqu'un d'autre : c'est l'écran qui
/// en décide (`isTripOwnedProvider`). La mise en favori du voyage, elle, est
/// dans le menu de sa fiche : elle porte sur le voyage, pas sur l'auteur.
class TripAuthorBar extends ConsumerWidget {
  const TripAuthorBar({super.key, required this.tripId});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ownerId = ref.watch(
      tripRequiredProvider(tripId).select((trip) => trip.ownerId),
    );

    final owner = ref.watch(userProfileAsyncProvider(ownerId));
    final profile = owner.value;

    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            // Un nom long rétrécit la capsule plutôt que de déborder, et ne
            // vient pas recouvrir les boutons du compte et de la recherche, à
            // gauche sur la même ligne.
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.5,
            ),
            child: ProfileCapsule(
              profil: owner,
              onTap: () => UserProfileRoute(ownerId.value).push(context),
              trailing: profile == null ? null : _AuthorMenu(profile: profile),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le menu de la capsule. Absent quand il n'aurait rien à proposer : un
/// visiteur ne peut pas suivre, et sur son propre voyage la capsule ne
/// s'affiche pas.
class _AuthorMenu extends ConsumerWidget {
  const _AuthorMenu({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (watchFollowing(ref, profile) == null) return const SizedBox.shrink();

    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [FollowMenuItem(profile: profile)],
      builder: (context, controller, _) => IconButton(
        icon: const Icon(Icons.menu, size: 18),
        tooltip: 'Actions sur ${profile.profileName}',
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 28, height: 28),
        onPressed: controller.isOpen ? controller.close : controller.open,
      ),
    );
  }
}
