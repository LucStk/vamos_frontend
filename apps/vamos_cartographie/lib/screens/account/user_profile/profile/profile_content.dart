import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_card.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_tab_contents.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_tabs.dart';
import 'package:vamos_cartographie/screens/account/user_profile/trips/user_trip_library.dart';
import 'package:vamos_cartographie/routing/presentation/app_page_scaffold.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le profil d'un autre utilisateur, en lecture seule. Les mêmes onglets pour
/// soi sont dans Home.
class ProfileContent extends StatelessWidget {
  const ProfileContent({
    super.key,
    required this.profile,
    required this.onOpenTrip,
    required this.onOpenUser,
  });

  final UserProfile profile;
  final ValueChanged<Trip> onOpenTrip;
  final ValueChanged<UserId> onOpenUser;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: context.l10n.profile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCard(profile: profile),
          const SizedBox(height: 32),
          ProfileTabs(
            // Sans les favoris, qui sont privés.
            tabs: const [
              ProfileTab.trips,
              ProfileTab.following,
              ProfileTab.followers,
            ],
            // Hauteur de page stable d'un onglet à l'autre : la carte du
            // profil ne bouge pas quand le contenu change.
            minContentHeight: MediaQuery.sizeOf(context).height * 0.5,
            contentBuilder: (context, tab) => switch (tab) {
              ProfileTab.trips => UserTripLibrary.viewer(
                userId: profile.id,
                onOpenTrip: onOpenTrip,
              ),
              ProfileTab.favorites => const SizedBox.shrink(),
              ProfileTab.following => UserFollowingList(
                userId: profile.id,
                onOpenUser: onOpenUser,
              ),
              ProfileTab.followers => UserFollowersList(
                userId: profile.id,
                onOpenUser: onOpenUser,
              ),
            },
          ),
        ],
      ),
    );
  }
}
