import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/favorite_state.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_favorite_button.dart';
import 'package:vamos_cartographie/ui_kit/inputs/options_menu_button.dart';

/// Le menu de la fiche d'un voyage, à droite de son titre : ce qu'on peut
/// faire du voyage sans le modifier — aujourd'hui, le suivre.
///
/// Absent quand il n'aurait rien à proposer : son propriétaire le retrouve
/// déjà dans ses voyages, et il n'y a pas d'autre entrée pour l'instant.
///
/// Un visiteur, lui, voit l'entrée : l'appui lui propose de se connecter, là
/// où une entrée absente passerait pour un oubli.
class TripMenu extends ConsumerWidget {
  const TripMenu({super.key, required this.tripId});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isTripOwnedProvider(tripId))) {
      return const SizedBox.shrink();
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
