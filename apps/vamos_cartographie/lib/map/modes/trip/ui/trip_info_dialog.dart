import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/entities/trip/sheet_pages/trip_info_sections.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_header.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/trip_menu.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';

/// La fiche du voyage, en dialog : son en-tête (son titre, et le menu du
/// voyage) règle sa taille,
/// de lui seul à toute la hauteur ; tirée vers le bas, elle quitte le voyage
/// pour l'exploration ([onClose]).
///
/// Elle s'ouvre à mi-hauteur, comme les fiches d'un jour ou d'une étape, et
/// se tire vers le haut jusqu'à tout l'écran disponible. Sa taille ne dépend
/// pas de l'onglet (aperçu, statistiques) ; leur contenu défile si besoin.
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

    return InfoDialog(
      // Le même cadre que les fiches d'un jour, d'un morceau, d'une étape :
      // en remontant de l'une à celle du voyage, la taille reste.
      key: kSelectionDialogKey,
      onClose: onClose,
      // Tirée vers le bas, la fiche du voyage rend la main à la découverte.
      backLabel: 'Quitter le voyage',
      onSettle: onSettle,
      contentKey: mode.tripId,
      // À droite du titre : ce qu'on peut faire du voyage de quelqu'un
      // d'autre. Rien pour le sien, le menu s'effaçant alors.
      actions: [TripMenu(tripId: mode.tripId)],
      // Le titre du voyage, modifiable par son propriétaire.
      header: TripHeader(
        title: trip.title,
        canEdit: !mode.readOnly,
        onRename: (title) async {
          ref
              .read(tripStoreProvider.notifier)
              .updateTrip(trip.copyWith(title: title));
          return null;
        },
      ),
      sections: tripInfoSections(trip, editable: !mode.readOnly),
    );
  }
}
