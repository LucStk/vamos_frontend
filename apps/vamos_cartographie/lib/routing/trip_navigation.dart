import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/recent_trips_provider.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

/// Ouvre [tripId] sur la carte, cadré sur le voyage, et referme les pages
/// posées par-dessus (profil, recherche d'utilisateurs…).
///
/// Un seul chemin pour « voir ce voyage » depuis une page : le cadrage vient
/// de [TripMode.open], donc du même mécanisme que le clic sur un voyage de la
/// carte, et il n'y a rien à redire ici de la caméra.
void openTripOnMap(BuildContext context, WidgetRef ref, TripId tripId) {
  ref.applyTransition(TripMode.open(tripId, focus: true));
  backToMap(context);
}

/// Supprime [tripId]. Si la carte le montrait (lecture, édition, chargement,
/// déplacement du départ), elle revient d'abord à l'exploration : sa lecture
/// chercherait sinon un voyage qui n'est plus dans le store.
///
/// D'abord, et non une fois la suppression réussie : la lecture du voyage ne
/// se démonte qu'au rendu suivant, et Riverpod recalculerait avant cela ce
/// qu'elle lit (`tripRequiredProvider`), sur un voyage déjà retiré. Partie
/// avant l'appel au serveur, la carte ne lit plus rien du voyage quand il
/// quitte le store. Si la suppression échoue, elle reste à l'exploration : le
/// voyage, lui, est toujours là.
///
/// Passe par le [ProviderContainer], pris avant d'attendre : la page qui
/// supprime peut se fermer pendant l'appel au serveur.
Future<void> deleteTripLeavingMap(BuildContext context, TripId tripId) async {
  final container = ProviderScope.containerOf(context, listen: false);

  final shown = switch (container.read(mapModeProvider)) {
    TripMode(tripId: final id) => id,
    PlaceExistingTripOrigin(tripId: final id) => id,
    _ => null,
  };
  if (shown == tripId) {
    container
        .read(appModeMachineProvider.notifier)
        .apply(Transition.to(const ExploreMode()));
  }

  final deleted = await container
      .read(tripStoreProvider.notifier)
      .deleteTrip(tripId);
  // Plus de voyage à rouvrir : il quitte aussi les récents.
  if (deleted.isRight()) {
    container.read(recentTripsProvider.notifier).forget(tripId);
  }
}

/// Revient à la carte, quelle que soit la pile de pages au-dessus : un simple
/// `pop()` ne reculerait que d'une page (vers la recherche, par exemple).
void backToMap(BuildContext context) => context.go('/');
