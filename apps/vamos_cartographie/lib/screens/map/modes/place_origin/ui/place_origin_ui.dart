import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';

import 'package:vamos_cartographie/screens/map/modes/place_origin/ui/trip_title_dialog.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dock/edit_dock.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/toolbox/tool_panel.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class PlaceOriginUi extends ConsumerWidget {
  const PlaceOriginUi(this.mode, {super.key});
  final PlaceOriginMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (mode) {
    PlaceNewTripOrigin m => _NewTripUi(m),
    PlaceExistingTripOrigin m => _ExistingTripUi(m),
  };
}

/// Création d'un voyage : barre de recherche (un résultat pose le départ) et
/// panneau pour valider le départ.
class _NewTripUi extends ConsumerWidget {
  const _NewTripUi(this.mode);
  final PlaceNewTripOrigin mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(modeSlotProvider(tripOriginSlot));

    return Stack(
      fit: StackFit.expand,
      children: [
        SearchTopSheet(onPicked: mode.placeAt),
        // Le même dock que les autres outils : le panneau, et sa croix
        // au-dessus de son coin haut droit, qui annule la création.
        EditDock(
          panelKey: 'new-trip-origin',
          onBack: () => ref.applyTransition(mode.cancel()),
          onClose: () => ref.applyTransition(mode.cancel()),
          panel: ToolPanel(
            hint: origin == null
                ? context.l10n.originPlaceHint
                : context.l10n.originAdjustHint,
            primary: ToolAction(
              icon: Icons.add_location_alt_outlined,
              label: context.l10n.originStartHere,
              onPressed: origin == null
                  ? null
                  : () => _validate(context, ref, origin.point),
            ),
          ),
        ),
      ],
    );
  }

  /// Le titre se demande après le choix du point ; refermer le dialog laisse
  /// le point en place sans créer le voyage.
  Future<void> _validate(
    BuildContext context,
    WidgetRef ref,
    WorldOffset origin,
  ) async {
    final title = await showTripTitleDialog(context);
    if (title == null) return;
    ref.applyTransition(mode.validate(origin, title: title));
  }
}

/// Déplacer le départ d'un voyage : le point suit le doigt, et un résultat de
/// recherche l'envoie à l'adresse choisie. On en sort par « Terminer », qui
/// ramène à la lecture du voyage.
class _ExistingTripUi extends ConsumerWidget {
  const _ExistingTripUi(this.mode);
  final PlaceExistingTripOrigin mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void done() => ref.applyTransition(mode.back);

    return Stack(
      fit: StackFit.expand,
      children: [
        SearchTopSheet(onPicked: mode.placeAt),
        EditDock(
          panelKey: 'move-origin',
          panel: ToolPanel(
            hint: context.l10n.originDragHint,
            primary: ToolAction(
              icon: Icons.check,
              label: context.l10n.commonDone,
              onPressed: done,
            ),
          ),
          onBack: done,
          onClose: done,
        ),
      ],
    );
  }
}
