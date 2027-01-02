import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:user_profile_application/domain/user_profile_model.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/routing/tabs_container.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_tab_contents.dart';
import 'package:vamos_cartographie/screens/account/user_profile/profile/profile_tabs.dart';
import 'package:vamos_cartographie/screens/account/user_profile/trips/user_trip_library.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

/// Home : ses voyages, ses favoris, et les gens qu'on suit ou qui nous
/// suivent, à un appui de n'importe quel onglet.
///
/// Un visiteur y est invité à se connecter.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);

    return Scaffold(
      body: TabBody(
        child: SafeArea(
          bottom: false,
          child: me == null ? const _SignIn() : _MyTabs(me: me),
        ),
      ),
      bottomNavigationBar: const MapSwitchBar(current: MapView.home),
    );
  }
}

class _MyTabs extends ConsumerWidget {
  const _MyTabs({required this.me});

  final UserId me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openTrip(Trip trip) => openTripOnMap(context, ref, trip.id);
    void openUser(UserId user) => UserProfileRoute(user.value).push(context);

    return DefaultTabController(
      length: ProfileTab.values.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final tab in ProfileTab.values)
                Tab(text: tab.label(context.l10n)),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final tab in ProfileTab.values)
                  SingleChildScrollView(
                    // Garde sa position quand on change d'onglet puis revient.
                    key: PageStorageKey(tab),
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    child: switch (tab) {
                      ProfileTab.trips => UserTripLibrary.editor(
                        userId: me,
                        onOpenTrip: openTrip,
                        onCreateTrip: () {
                          ref.applyTransition(
                            Transition.to(PlaceNewTripOrigin()),
                          );
                          backToMap(context);
                        },
                        onDeleteTrip: (tripId) =>
                            deleteTripLeavingMap(context, tripId),
                      ),
                      ProfileTab.favorites => UserFavoriteTrips(
                        userId: me,
                        onOpenTrip: openTrip,
                      ),
                      ProfileTab.following => UserFollowingList(
                        userId: me,
                        onOpenUser: openUser,
                      ),
                      ProfileTab.followers => UserFollowersList(
                        userId: me,
                        onOpenUser: openUser,
                      ),
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignIn extends StatelessWidget {
  const _SignIn();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.homeNeedsAccount,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => const LoginRoute().push(context),
              child: Text(context.l10n.loginSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
