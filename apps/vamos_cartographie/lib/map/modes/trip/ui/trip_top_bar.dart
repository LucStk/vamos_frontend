import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_travel_stats_provider.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_header.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_menu.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_status_button.dart';
import 'package:vamos_cartographie/map/entities/day/sheet_pages/run_stats.dart'
    show formatDistance;
import 'package:vamos_cartographie/map/modes/trip/ui/trip_author_bar.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog_subtitle.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';

/// Le haut de l'écran d'un voyage : à gauche le retour ([onBack]), puis la
/// barre du voyage (son titre, modifiable par son propriétaire, ses chiffres,
/// son statut et son menu). Dessous, la capsule de qui l'a créé et, à droite,
/// les contrôles de la carte ([below]).
class TripTopBar extends ConsumerWidget {
  const TripTopBar({
    super.key,
    required this.mode,
    required this.onBack,
    this.below = const [],
  });

  final TripReadyMode mode;

  /// Revient d'où l'on vient : l'exploration, ou la page qui a ouvert le
  /// voyage (l'Atlas, par exemple).
  final VoidCallback onBack;

  /// Sous la barre, à droite, de haut en bas.
  final List<Widget> below;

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
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Material(
                  elevation: kSheetElevation,
                  shape: const CircleBorder(),
                  color: theme.colorScheme.surface,
                  child: IconButton(
                    tooltip: 'Retour',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Material(
                    elevation: kSheetElevation,
                    borderRadius: BorderRadius.circular(16),
                    color: theme.colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 4, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TripHeader(
                                  title: trip.title,
                                  placeholder: 'Voyage sans titre',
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
                                // Sa durée, sa distance, sa mobilité
                                // principale.
                                if (!stats.isEmpty)
                                  InfoDialogSubtitle(
                                    values: [
                                      '${stats.totalDays} jour${stats.totalDays > 1 ? 's' : ''}',
                                      formatDistance(stats.totalDistanceM),
                                    ],
                                    mobility: mainMobility,
                                  ),
                              ],
                            ),
                          ),
                          TripStatusButton(
                            trip: trip,
                            editable: !mode.readOnly,
                          ),
                          TripMenu(tripId: mode.tripId),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TripAuthorBar(tripId: mode.tripId),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, control) in below.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      control,
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
