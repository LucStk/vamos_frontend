import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/domain/domain.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/domain_features/auth/presentation/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/domain_features/auth/providers/providers.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/favorite_state.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/user_profile/providers/favorite_trips_providers.dart';
import 'package:vamos_cartographie/l10n/app_locale_provider.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Met le voyage en favori, ou l'en retire. La liste des favoris est mise à
/// jour de façon optimiste : l'icône change tout de suite, et un échec se dit
/// par une notification.
///
/// Partagé par les boutons des cartes et de la barre du voyage.
Future<void> toggleFavoriteTrip(
  WidgetRef ref,
  TripId tripId, {
  required bool isFavorite,
}) async {
  final me = ref.read(currentUserIdProvider);
  if (me == null) return;

  final notifier = ref.read(favoriteTripsProvider(me).notifier);
  // Lu avant l'appel réseau : le bouton peut avoir disparu après.
  final notifications = ref.read(notificationQueueProvider.notifier);
  final l10n = ref.read(appLocalizationsProvider);
  try {
    isFavorite
        ? await notifier.remove(tripId)
        : await notifier.add(ref.read(tripSummaryProvider(tripId)));
  } catch (_) {
    notifications.show(
      message: isFavorite
          ? l10n.favoriteRemoveFailed
          : l10n.favoriteAddFailed,
      type: NotificationType.error,
    );
  }
}

/// Met le voyage en favori, ou l'en retire.
///
/// Absent pour le propriétaire du voyage, qui le retrouve déjà dans ses
/// voyages, et pour un visiteur sauf si [askVisitorToSignIn]. L'affichage suit
/// [isFavoriteTripProvider] : la liste des favoris est mise à jour de façon
/// optimiste, l'icône change donc tout de suite.
class TripFavoriteButton extends ConsumerWidget {
  const TripFavoriteButton({
    super.key,
    required this.tripId,
    this.askVisitorToSignIn = false,
  });

  final TripId tripId;

  /// Pour un visiteur : le bouton s'affiche quand même, et l'appui propose de
  /// se connecter. Le panneau des voyages s'en sert, là où un bouton absent
  /// passerait pour un oubli.
  final bool askVisitorToSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    if (me == null) {
      if (!askVisitorToSignIn) return const SizedBox.shrink();
      return IconButton.filledTonal(
        tooltip: context.l10n.favoriteAdd,
        icon: const Icon(Icons.bookmark_border),
        onPressed: () => showSignInRequiredDialog(
          context,
          message: context.l10n.signInRequiredFavorite,
        ),
      );
    }
    if (ref.watch(isTripOwnedProvider(tripId))) {
      return const SizedBox.shrink();
    }

    // Liste des favoris pas encore chargée (ou en erreur) : on ne sait pas
    // dans quel sens irait le bouton.
    final isFavorite = ref.watch(isFavoriteTripProvider(tripId)).value;
    if (isFavorite == null) return const SizedBox.shrink();

    return IconButton.filledTonal(
      tooltip: isFavorite
          ? context.l10n.favoriteRemove
          : context.l10n.favoriteAdd,
      icon: Icon(isFavorite ? Icons.bookmark : Icons.bookmark_border),
      onPressed: () => toggleFavoriteTrip(ref, tripId, isFavorite: isFavorite),
    );
  }
}
