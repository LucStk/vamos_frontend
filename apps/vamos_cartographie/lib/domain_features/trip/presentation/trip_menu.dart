import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/favorite_state.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_favorite_button.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_status_button.dart';
import 'package:vamos_cartographie/ui_kit/inputs/options_menu_button.dart';

/// Le menu du voyage, au bout de sa barre (les trois points).
///
/// Son propriétaire y change le statut du voyage. Les autres peuvent le
/// suivre ; un visiteur voit aussi l'entrée, dont l'appui lui propose de se
/// connecter, là où une entrée absente passerait pour un oubli.
class TripMenu extends ConsumerWidget {
  const TripMenu({super.key, required this.tripId});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isTripOwnedProvider(tripId))) {
      final trip = ref.watch(tripRequiredProvider(tripId));
      return OptionsMenuButton(
        tooltip: 'Actions sur le voyage',
        iconSize: 24,
        itemBuilder: (_) => [tripStatusMenuItem(context, trip)],
      );
    }

    final signedIn = ref.watch(currentUserIdProvider) != null;
    // Liste des favoris pas encore chargée (ou en erreur) : on ne sait pas
    // dans quel sens irait l'entrée, donc rien à proposer.
    final isFavorite = signedIn
        ? ref.watch(isFavoriteTripProvider(tripId)).value
        : false;
    if (isFavorite == null) return const SizedBox.shrink();

    return OptionsMenuButton(
      tooltip: 'Actions sur le voyage',
      iconSize: 24,
      itemBuilder: (_) => [
        optionsMenuItem(
          icon: isFavorite ? Icons.bookmark : Icons.bookmark_border,
          label: isFavorite ? 'Ne plus suivre' : 'Suivre ce voyage',
          onTap: () => signedIn
              ? toggleFavoriteTrip(ref, tripId, isFavorite: isFavorite)
              : showSignInRequiredDialog(context, action: 'suivre un voyage'),
        ),
      ],
    );
  }
}
