import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_travel_stats_provider.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_header.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_favorite_button.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_status_button.dart';
import 'package:vamos_cartographie/screens/map/entities/day/sheet_pages/run_stats.dart'
    show formatDistance;
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_author_bar.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog_subtitle.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le haut de l'écran d'un voyage : à gauche le retour ([onBack]), puis la
/// barre du voyage : son titre, modifiable par son propriétaire, et dessous ses
/// chiffres et qui l'a créé ; son statut posé sur le bas du cadre. Chez un
/// autre, de quoi le mettre en favori, hors du cadre, sur son coin en haut à
/// droite.
class TripTopBar extends ConsumerWidget {
  const TripTopBar({super.key, required this.mode, required this.onBack});

  final TripReadyMode mode;

  /// Revient d'où l'on vient : l'exploration, ou la page qui a ouvert le
  /// voyage (l'Atlas, par exemple).
  final VoidCallback onBack;

  /// Le bouton favori : sa taille, et ce qu'il mord sur le coin du cadre.
  static const _favoriteSize = 40.0;
  static const _favoriteOverlap = 12.0;

  /// Marge autour de la barre. En haut, le bouton favori y dépasse du cadre.
  static const _margin = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final trip = ref.watch(tripRequiredProvider(mode.tripId));
    final stats = ref.watch(tripTravelStatsProvider(mode.tripId));
    // La plus présente des mobilités : les parts sont déjà dans cet ordre.
    final mainMobility = stats.shares.isEmpty
        ? null
        : stats.shares.first.mobility;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_margin, 0, _margin, _margin),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: _margin),
                  child: Material(
                    elevation: kSheetElevation,
                    shape: const CircleBorder(),
                    color: theme.colorScheme.surface,
                    child: IconButton(
                      tooltip: context.l10n.commonBack,
                      icon: const Icon(Icons.arrow_back),
                      onPressed: onBack,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  // Le statut se pose sur le bas du cadre, au milieu : il ne
                  // prend pas de place dans la barre. La marge du bas le
                  // garde dans la barre pour le toucher.
                  child: Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: _margin,
                          right: mode.readOnly
                              ? _favoriteSize - _favoriteOverlap
                              : 0,
                          bottom: 12,
                        ),
                        child: Material(
                          elevation: kSheetElevation,
                          borderRadius: BorderRadius.circular(16),
                          color: theme.colorScheme.surface,
                          child: Padding(
                            // À droite, le titre passe à côté du bouton favori.
                            padding: EdgeInsets.fromLTRB(
                              14,
                              6,
                              mode.readOnly ? _favoriteOverlap + 2 : 8,
                              14,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TripHeader(
                                  title: trip.title,
                                  placeholder: context.l10n.tripUntitled,
                                  canEdit: !mode.readOnly,
                                  onRename: (title) async {
                                    ref
                                        .read(tripStoreProvider.notifier)
                                        .updateTrip(
                                          trip.copyWith(title: title),
                                        );
                                    return null;
                                  },
                                ),
                                // Dessous : ses chiffres (durée, distance,
                                // mobilité principale), et qui l'a créé.
                                Row(
                                  children: [
                                    Expanded(
                                      child: stats.isEmpty
                                          ? const SizedBox.shrink()
                                          : InfoDialogSubtitle(
                                              values: [
                                                context.l10n.tripDaysCount(
                                                  stats.totalDays,
                                                ),
                                                formatDistance(
                                                  context.l10n,
                                                  stats.totalDistanceM,
                                                ),
                                              ],
                                              mobility: mainMobility,
                                            ),
                                    ),
                                    TripAuthorBar(tripId: mode.tripId),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (mode.readOnly)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: IconButtonTheme(
                            data: IconButtonThemeData(
                              style: IconButton.styleFrom(
                                fixedSize: const Size.square(_favoriteSize),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                elevation: kSheetElevation,
                                shadowColor: theme.colorScheme.shadow,
                              ),
                            ),
                            child: TripFavoriteButton(
                              tripId: mode.tripId,
                              askVisitorToSignIn: true,
                            ),
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: mode.readOnly
                            ? _favoriteSize - _favoriteOverlap
                            : 0,
                        bottom: 0,
                        child: Center(
                          child: TripStatusBadge(
                            status: trip.status,
                            onTap: mode.readOnly
                                ? null
                                : () => showTripStatusPicker(context, trip),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
