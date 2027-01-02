import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/explore/ui/explore_menu.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/map_search_bar.dart';
import 'package:vamos_cartographie/screens/map/modes/toolbox_entrance.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_chrome_visibility.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/layers_rail.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/route_cursor.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/route_end_handle.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/pin/pin_popup.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/magnet_button.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/trip_edit_toolbar.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dock/edit_dock.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/location/user_location_button.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/menus/map_point_menu.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le panneau du dock et la clé qui l'identifie : changer la clé l'échange en
/// fondu, la garder le met seulement à jour (voir [EditDock]).
typedef DockPanel = ({Object key, Widget panel});

/// Les slots dont le choix du panneau peut dépendre, et le calcul en cours.
///
/// Sans outil actif, ce n'est pas le mode qui décide du panneau mais ce que
/// l'utilisateur désigne : le curseur posé, ou l'étape sélectionnée.
final class PanelSlots {
  const PanelSlots({
    required this.cursor,
    required this.selection,
    this.busy = false,
  });

  final SearchResultMarker? cursor;
  final MapObject? selection;

  /// Un calcul est en route : son panneau permet de l'annuler.
  final bool busy;
}

/// UI de toute la famille « édition du trip ».
///
/// En haut, la barre de recherche d'Explorer ([MapSearchBar]), où le retour au
/// voyage prend la place du compte.
///
/// En bas, les calques ([LayersRail]) ; au-dessus, la barre d'outils
/// ([TripEditToolbar]) ; au-dessus encore, à droite, la position. Le tout
/// glisse depuis le bord droit de l'écran en entrant dans l'édition, et y
/// repart en sortant ([ToolboxEntrance]). Le panneau de l'outil ou de l'action
/// ouverte (avec sa croix) se déploie au-dessus des outils ([EditDock]).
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
  /// par défaut de [MapSearchBar] (poser le curseur).
  final Transition Function(WorldOffset point)? onSearchPicked;

  /// Retour : vers la lecture, en abandonnant l'outil ouvert. Sans outil,
  /// `back` refermerait d'abord le panneau ; la flèche, elle, sort.
  Transition get _leave => switch (mode) {
    final TripEditMode m => m.exit,
    final m => m.closeTool,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = PanelSlots(
      cursor: ref.watch(modeSlotProvider(searchResultMarkerSlot)),
      selection: ref.watch(modeSelectionProvider),
      busy: ref.watch(modeBusyProvider),
    );
    final dock = panel?.call(slots);
    // La boîte à outils qui s'en va : seul le dock repart, en glissant.
    final motion = ToolboxEntrance.of(context);
    final leaving = motion?.leaving ?? false;
    final dialogHides = ref.watch(tripDialogHidesChromeProvider);
    final hideChrome = dialogHides || leaving;
    // Un pin ou le curseur porté au doigt : son menu revient au lâcher.
    final lifted = ref.watch(modeSlotProvider(liftedPointSlot)) ?? false;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Choisir une portion de route : la carte reste dégagée.
        if (!hideChrome)
          KeyedSubtree(
            key: const ValueKey('search'),
            child: MapSearchBar(
              leading: IconButton(
                tooltip: context.l10n.backToTripTooltip,
                icon: const Icon(Icons.arrow_back),
                onPressed: () => ref.applyTransition(_leave),
              ),
              onPicked: onSearchPicked,
            ),
          ),
        // La fin de la route, glissée sur la carte pour l'avancer ou la
        // reculer : ce qui fait suivre la route.
        if (!leaving && mode is TripEditMode)
          KeyedSubtree(
            key: const ValueKey('route-end'),
            child: RouteEndHandle(tripId: mode.tripId),
          ),
        // Le curseur posé : son menu, au-dessus de lui. Toucher la carte
        // ailleurs le déplace, la croix ou le retour le retire.
        if (slots.cursor case final cursor? when !hideChrome && !lifted)
          KeyedSubtree(
            key: const ValueKey('cursor'),
            child: MapPointMenu(
              at: cursor.point,
              actions: [
                // Le crayon en main : on trace, on ne pose pas de pin.
                if (mode is! SketchEdition)
                  MapMenuAction(
                    icon: Icons.push_pin_outlined,
                    label: context.l10n.pinPlace,
                    onTap: () => ref.applyTransition(
                      CursorActions.createPin(mode.tripId, cursor.point),
                    ),
                  ),
                // La route effectuée : un curseur sur l'itinéraire suivi.
                if (followsItinerary(ref, mode.tripId))
                  MapMenuAction(
                    icon: Icons.fast_forward,
                    label: context.l10n.routeExtendToHere,
                    onTap: () => moveRouteEnd(
                      ref,
                      context,
                      mode.tripId,
                      cursor.point,
                      forward: true,
                    ),
                  ),
              ],
            ),
          ),
        // Un point d'intérêt touché : son menu, au-dessus de lui.
        if (ref.watch(modeOverlayProvider) case TapMenu(
          object: final MapPoi poi,
        ) when !hideChrome)
          KeyedSubtree(
            key: ValueKey(('poi', poi.id)),
            child: _PoiMenu(tripId: mode.tripId, poi: poi),
          ),
        // Un point de la ligne touché : son menu, au-dessus de lui.
        if (mode case final SketchLining lining when !hideChrome)
          if (ref.watch(modeSlotProvider(lineToolSlot))?.menu case final point?)
            KeyedSubtree(
              key: ValueKey(('line-point', point.line, point.index)),
              child: MapPointMenu(
                at: point.at,
                actions: [
                  MapMenuAction(
                    icon: Icons.delete_outline,
                    label: context.l10n.pointDelete,
                    onTap: () => ref.applyTransition(lining.removePoint(point)),
                  ),
                ],
              ),
            ),
        // Un pin désigné : son menu, au-dessus de lui.
        if (slots.selection case final MapPin pin
            when !hideChrome && !lifted && mode is TripEditMode)
          KeyedSubtree(
            key: ValueKey(('pin', pin.id)),
            child: PinPopup(
              pin: pin,
              remove: (mode as TripEditMode).removePin(pin),
              deselect: (mode as TripEditMode).deselect,
            ),
          ),
        KeyedSubtree(
          key: const ValueKey('dock'),
          child: (motion?.slide ?? _still)(
            EditDock(
              panel: dock?.panel,
              panelKey: dock?.key,
              toolbar: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [MagnetNotice(mode.tripId), TripEditToolbar(mode)],
              ),
              abovePanel: const _LocationButton(),
              // Les calques, toujours là, sous les outils.
              belowToolbar: dialogHides
                  ? null
                  : LayersRail(tripId: mode.tripId, mode: mode),
              // Comme le retour système : fermer le panneau d'abord, quitter
              // l'édition ensuite.
              onBack: () => ref.applyTransition(mode.back),
              onClose: () => ref.applyTransition(mode.closeTool),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _still(Widget child) => child;
}

/// Le menu d'un point d'intérêt : ce qu'il est, et y placer un pin.
class _PoiMenu extends ConsumerWidget {
  const _PoiMenu({required this.tripId, required this.poi});

  final TripId tripId;
  final MapPoi poi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = poiLabels(context, ref, poi);
    return MapPointMenu(
      at: poi.position,
      title: labels.title,
      description: labels.description,
      actions: [
        MapMenuAction(
          icon: Icons.push_pin_outlined,
          label: context.l10n.pinPlace,
          onTap: () => ref.applyTransition(
            CursorActions.createPin(tripId, poi.position).closingOverlay(),
          ),
        ),
      ],
    );
  }
}

/// La position, en bas à droite : le bouton d'Explorer, en plus grand.
class _LocationButton extends StatelessWidget {
  const _LocationButton();

  @override
  Widget build(BuildContext context) => Material(
    elevation: 4,
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    clipBehavior: Clip.antiAlias,
    child: const UserLocationButton(size: 56, iconSize: 30),
  );
}
