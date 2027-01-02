import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/routing/tabs_container.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/screens/account/user_profile/trips/user_trip_library.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

/// Home : ses propres voyages, à un appui de n'importe quel onglet.
///
/// La bibliothèque de « Mon profil », sans le reste du profil : ouvrir, créer,
/// supprimer. Un visiteur y est invité à se connecter.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);

    return Scaffold(
      body: TabBody(
        child: SafeArea(
          bottom: false,
          child: me == null
              ? const _SignIn()
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                  child: UserTripLibrary.editor(
                    userId: me,
                    onOpenTrip: (trip) => openTripOnMap(context, ref, trip.id),
                    onCreateTrip: () {
                      ref.applyTransition(Transition.to(PlaceNewTripOrigin()));
                      backToMap(context);
                    },
                    onDeleteTrip: (tripId) =>
                        deleteTripLeavingMap(context, tripId),
                  ),
                ),
        ),
      ),
      bottomNavigationBar: const MapSwitchBar(current: MapView.home),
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
