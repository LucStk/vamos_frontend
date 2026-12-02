import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_chrome_visibility.dart';
import 'package:vamos_cartographie/map/ui/chrome/dock/edit_dock.dart';

/// Le panneau du dock et la clé qui l'identifie : changer la clé l'échange en
/// fondu, la garder le met seulement à jour (voir [EditDock]).
typedef DockPanel = ({Object key, Widget panel});

/// Les slots dont le choix du panneau peut dépendre.
///
/// Sans outil actif, ce n'est pas le mode qui décide du panneau mais ce que
/// l'utilisateur désigne : le curseur posé, ou l'étape sélectionnée.
final class PanelSlots {
  const PanelSlots({required this.cursor, required this.selection});

  final SearchResultMarker? cursor;
  final MapObject? selection;
}

/// UI de toute la famille « édition du trip ».
///
/// Il n'y a plus de barre d'outils : on atteint les outils par la carte (le
/// curseur, la route, une étape). Reste un seul contrôle, [EditDock] : une
/// flèche retour en bas à gauche, dont le panneau est tiré vers la droite
/// (avec sa croix en haut) dès qu'un outil ou une action est ouvert.
///
/// Ne décide de rien : `viewFor` lui donne le panneau à montrer et ce que fait
/// le choix d'un résultat de recherche. Ne lit que ce qui décide du panneau ;
/// chaque panneau lit ses propres données, pour que le dock ne se reconstruise
/// pas à chaque changement de tracé.
@Dependencies([modeSelection, ModeMachine])
class TripEditUi extends ConsumerWidget {
  const TripEditUi(this.mode, {super.key, this.panel, this.onSearchPicked});

  final TripMode mode;

  /// Le panneau de ce mode, ou null s'il n'en a pas.
  final DockPanel? Function(PanelSlots slots)? panel;

  /// Ce que fait le choix d'un résultat de recherche ; null : le comportement
  /// par défaut de [SearchTopSheet] (poser le curseur).
  final Transition Function(WorldOffset point)? onSearchPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = PanelSlots(
      cursor: ref.watch(modeSlotProvider(searchResultMarkerSlot)),
      selection: ref.watch(modeSelectionProvider),
    );
    final dock = panel?.call(slots);
    final hideChrome = ref.watch(tripDialogHidesChromeProvider);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Choisir une portion de route : la carte reste dégagée.
        if (!hideChrome)
          KeyedSubtree(
            key: const ValueKey('search'),
            child: SearchTopSheet(onPicked: onSearchPicked),
          ),
        KeyedSubtree(
          key: const ValueKey('dock'),
          child: EditDock(
            panel: dock?.panel,
            panelKey: dock?.key,
            // Comme le retour système : fermer le panneau d'abord, quitter
            // l'édition ensuite.
            onBack: () => ref.applyTransition(mode.back),
            onClose: () => ref.applyTransition(mode.closeTool),
          ),
        ),
      ],
    );
  }
}
