import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/favorite_state.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_favorite_button.dart';

/// Le menu de la fiche d'un voyage, à droite de son titre : ce qu'on peut
/// faire du voyage sans le modifier — aujourd'hui, le suivre.
///
/// Absent quand il n'aurait rien à proposer : son propriétaire le retrouve
/// déjà dans ses voyages, et il n'y a pas d'autre entrée pour l'instant.
class TripMenu extends ConsumerWidget {
  const TripMenu({super.key, required this.tripId});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isTripOwnedProvider(tripId))) {
      return const SizedBox.shrink();
    }

    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [TripFavoriteMenuItem(tripId: tripId)],
      builder: (context, controller, _) => IconButton(
        icon: const Icon(Icons.menu),
        tooltip: 'Actions sur le voyage',
        visualDensity: VisualDensity.compact,
        onPressed: controller.isOpen ? controller.close : controller.open,
      ),
    );
  }
}

/// « Suivre ce voyage » / « Ne plus suivre », dans un menu.
///
/// Un visiteur la voit aussi : l'appui lui propose de se connecter, là où une
/// entrée absente passerait pour un oubli. Voir [TripFavoriteButton], qui est
/// la même action en bouton.
class TripFavoriteMenuItem extends ConsumerWidget {
  const TripFavoriteMenuItem({super.key, required this.tripId});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    if (me == null) {
      return MenuItemButton(
        leadingIcon: const Icon(Icons.bookmark_border),
        onPressed: () => showSignInRequiredDialog(
          context,
          action: 'suivre un voyage',
        ),
        child: const Text('Suivre ce voyage'),
      );
    }

    // Liste des favoris pas encore chargée (ou en erreur) : on ne sait pas
    // dans quel sens irait l'entrée.
    final isFavorite = ref.watch(isFavoriteTripProvider(tripId)).value;
    if (isFavorite == null) return const SizedBox.shrink();

    return MenuItemButton(
      leadingIcon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_border),
      onPressed: () => toggleFavoriteTrip(ref, tripId, isFavorite: isFavorite),
      child: Text(isFavorite ? 'Ne plus suivre' : 'Suivre ce voyage'),
    );
  }
}
