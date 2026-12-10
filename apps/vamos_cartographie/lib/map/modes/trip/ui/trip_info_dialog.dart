import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_travel_stats_provider.dart';
import 'package:vamos_cartographie/map/entities/day/sheet_pages/run_stats.dart'
    show formatDistance;
import 'package:vamos_cartographie/map/entities/trip/sheet_pages/trip_info_sections.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_header.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_menu.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_status_button.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog_subtitle.dart';

/// La fiche du voyage, en dialog : son en-tête (son titre et ses chiffres,
/// son statut et le menu du voyage) règle sa taille,
/// de lui seul à toute la hauteur ; tirée vers le bas, elle quitte le voyage
/// pour l'exploration ([onClose]).
///
/// Elle s'ouvre aux deux cinquièmes de la hauteur, comme les fiches d'un jour
/// ou d'une étape, et se tire vers le haut jusqu'à tout l'écran disponible.
/// Sa taille ne dépend pas de son contenu, qui défile si besoin.
class TripInfoDialog extends ConsumerWidget {
  const TripInfoDialog({
    super.key,
    required this.mode,
    required this.onClose,
    this.onSettle,
  });

  final TripReadyMode mode;
  final VoidCallback onClose;

  /// Voir [InfoDialog.onSettle].
  final ValueChanged<double>? onSettle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripRequiredProvider(mode.tripId));
    final stats = ref.watch(tripTravelStatsProvider(mode.tripId));
    // La plus présente des mobilités : les parts sont déjà dans cet ordre.
    final mainMobility = stats.shares.isEmpty
        ? null
        : stats.shares.first.mobility;

    return InfoDialog(
      // Le même cadre que les fiches d'un jour, d'un morceau, d'une étape :
      // en remontant de l'une à celle du voyage, la taille reste.
      key: kSelectionDialogKey,
      onClose: onClose,
      // Tirée vers le bas, la fiche du voyage rend la main à la découverte.
      backLabel: 'Quitter le voyage',
      onSettle: onSettle,
      contentKey: mode.tripId,
      // Au bout de la ligne du titre : où en est le voyage, puis ce qu'on
      // peut en faire. Un lecteur ne voit ni l'un (statut non dit) ni l'autre
      // (menu vide) s'il n'y a rien à montrer.
      actions: [
        TripStatusButton(trip: trip, editable: !mode.readOnly),
        TripMenu(tripId: mode.tripId),
      ],
      // Le titre du voyage, modifiable par son propriétaire, et sous lui ses
      // chiffres : sa durée, sa distance, sa mobilité principale.
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripHeader(
            title: trip.title,
            canEdit: !mode.readOnly,
            onRename: (title) async {
              ref
                  .read(tripStoreProvider.notifier)
                  .updateTrip(trip.copyWith(title: title));
              return null;
            },
          ),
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
      sections: tripInfoSections(trip, editable: !mode.readOnly),
    );
  }
}
