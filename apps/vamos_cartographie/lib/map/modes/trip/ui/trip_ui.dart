// On passe en StatefulConsumerWidget pour pouvoir stocker l'état "isAtMin"
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/map/entities/day/dialog/day_of_waypoint.dart';
import 'package:vamos_cartographie/domain_features/day/providers/day_providers.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/entities/day/dialog/day_info_dialog.dart';
import 'package:vamos_cartographie/map/entities/waypoint/dialog/waypoint_info_dialog.dart';
import 'package:vamos_cartographie/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_author_bar.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_chrome_visibility.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_edit_menus.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_info_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_origin_panel.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_ready_dock.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_selection_camera.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_title_banner.dart';
import 'package:vamos_cartographie/map/ui/chrome/dock/edit_dock.dart';

class TripReadyUi extends ConsumerStatefulWidget {
  const TripReadyUi(this.mode, {super.key});

  final TripReadyMode mode;

  @override
  ConsumerState<TripReadyUi> createState() => _TripReadyUiState();
}

class _TripReadyUiState extends ConsumerState<TripReadyUi> {
  TripReadyMode get mode => widget.mode;

  @override
  void initState() {
    super.initState();
    // On revient d'un autre mode (déplacement d'une étape, sélection d'une
    // portion, édition) avec une fiche déjà ouverte : la sélection n'a pas
    // changé, rien ne la cadre. On le fait ici, une fois la fiche en place.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = ref.read(modeSelectionProvider);
      if (selected == null) return;
      frameSelection(
        ref,
        mode.tripId,
        selected,
        padding: selectionFramePadding(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(modeSelectionProvider);
    // Un curseur posé (propriétaire) : son panneau remplace le dock.
    final cursor = mode.readOnly
        ? null
        : ref.watch(modeSlotProvider(searchResultMarkerSlot));

    // Un jour, un morceau ou un waypoint choisi : la caméra le cadre, dans la
    // partie de la carte que son dialog laisse libre.
    final framePadding = selectionFramePadding(context);
    ref.listen(modeSelectionProvider, (previous, next) {
      frameSelection(ref, mode.tripId, next, padding: framePadding);
    });

    // Le voyage, un jour, un de ses morceaux et un waypoint sont des dialogs
    // qui portent leurs boutons dans leur en-tête :
    // - tous : la croix, en haut à droite ;
    // - un jour : jour précédent et jour suivant, autour de son titre (grisés
    //   s'il n'y en a pas) ;
    // - un morceau : retour au jour ;
    // - une étape : retour à son jour, et (propriétaire) déplacement.
    final days = ref.watch(routeDaysProvider(mode.tripId));
    VoidCallback goToDay(RouteDay day) => () => ref.applyTransition(
      Transition.set<MapObject>(
        selectionSlot,
        MapDaySegment(tripId: mode.tripId, endsAt: day.endsAt),
      ),
    );
    void back() => ref.applyTransition(mode.back);
    void close() => ref.applyTransition(mode.closeSheet);

    Widget? dialog;
    switch (selected) {
      case MapTrip():
        dialog = TripInfoDialog(
          key: const ValueKey('trip_dialog'),
          mode: mode,
          onClose: close,
        );
      case MapWaypoint(:final id):
        final waypoint = ref.watch(waypointProvider(mode.tripId, id));
        final day = dayOfWaypoint(waypoint, days);
        dialog = WaypointInfoDialog(
          key: const ValueKey('waypoint_dialog'),
          mode: mode,
          id: id,
          onClose: close,
          onBack: day == null ? back : goToDay(day),
          backTooltip: day == null ? 'Retour' : 'Retour à la journée',
          onMove: mode.readOnly
              ? null
              : () => ref.applyTransition(mode.editWaypoint(id)),
        );
      // Un seul widget pour le jour et ses morceaux : passer de l'un à
      // l'autre ne referme pas le dialog.
      case MapDaySegment(:final endsAt):
        final index = days.indexWhere((d) => d.endsAt == endsAt);
        final previous = index < 0
            ? null
            : days.take(index).where((d) => d.hasGeometry).lastOrNull;
        final next = index < 0
            ? null
            : days.skip(index + 1).where((d) => d.hasGeometry).firstOrNull;
        dialog = DayInfoDialog(
          key: const ValueKey('day_dialog'),
          mode: mode,
          endsAt: endsAt,
          onClose: close,
          onPrevious: previous == null ? null : goToDay(previous),
          onNext: next == null ? null : goToDay(next),
        );
      case MapDayRun(:final endsAt, :final spanId):
        dialog = DayInfoDialog(
          key: const ValueKey('day_dialog'),
          mode: mode,
          endsAt: endsAt,
          spanId: spanId,
          onClose: close,
          onBack: back,
        );
      default:
        break;
    }
    final infoOpen = dialog != null;
    final hideChrome = ref.watch(tripDialogHidesChromeProvider);
    // Un voyage qui n'a que son départ : on y trace, on déplace l'origine,
    // mais on n'y pose pas d'étape — il n'y a pas encore de route où
    // l'accrocher.
    final hasRoute = ref.watch(
      routeStoreProvider(
        mode.tripId,
      ).select((s) => s.route?.current.geometry.isNotEmpty ?? false),
    );

    // Chaque enfant a sa clé : en retirer un (recherche) ou en ajouter un
    // (dialog) ne décale pas les autres, dont l'état est conservé.
    return Stack(
      fit: StackFit.expand,
      children: [
        // Jour, morceau, waypoint : la carte reste dégagée.
        if (!hideChrome)
          KeyedSubtree(
            key: const ValueKey('search'),
            // Un résultat de recherche pose le curseur et referme la fiche.
            child: SearchTopSheet(
              onPicked: mode.readOnly ? null : mode.placeCursorAt,
            ),
          ),
        // Le voyage de quelqu'un d'autre : qui l'a créé, le suivre, mettre le
        // voyage en favori. Rien pour le sien.
        if (!hideChrome && mode.readOnly)
          KeyedSubtree(
            key: const ValueKey('author'),
            child: TripAuthorBar(tripId: mode.tripId),
          ),
        // Une fiche ouverte, qui porte ses propres boutons.
        ?dialog,
        // Sans fiche : le dock, ou le panneau du curseur. Les deux ne vont pas
        // ensemble : poser le curseur referme la fiche.
        if (cursor != null || !infoOpen)
          KeyedSubtree(
            key: const ValueKey('dock'),
            child: cursor != null
                // Mêmes propositions qu'en édition : tracer jusqu'ici, créer une
                // étape. La croix retire le curseur, comme le retour.
                ? EditDock(
                    panel: CursorPanel(
                      tripId: mode.tripId,
                      cursor: cursor,
                      canTrace: true,
                      // Sans route, le curseur ne sert qu'à demander une
                      // génération jusqu'au point touché.
                      canCreateWaypoint: hasRoute,
                      sketchTrace: hasRoute,
                      showClear: false,
                    ),
                    // Libre ou accroché à la route : deux panneaux différents.
                    panelKey: (
                      'cursor',
                      cursor.anchor == null ? 'free' : 'route',
                    ),
                    onBack: () => ref.applyTransition(mode.back),
                    onClose: () => ref.applyTransition(CursorActions.clear()),
                  )
                // Rien d'ouvert : retour à la carte principale, et la fiche
                // du voyage à droite.
                : TripReadyDock(
                    left: (
                      icon: Icons.map_outlined,
                      tooltip: 'Retour à la carte',
                      onPressed: back,
                    ),
                    right: (
                      icon: TripReadyDock.infoIcon,
                      tooltip: 'Informations du voyage',
                      onPressed: () => ref.applyTransition(mode.showInfo),
                    ),
                  ),
          ),
        // Rien d'ouvert sur un voyage réduit à son départ : de quoi le
        // déplacer ou tracer depuis lui, au-dessus du dock.
        if (!hasRoute && !mode.readOnly && cursor == null && !infoOpen)
          KeyedSubtree(
            key: const ValueKey('origin'),
            child: TripOriginPanel(mode: mode),
          ),
        KeyedSubtree(key: const ValueKey('menus'), child: TripEditMenus(mode)),
        // À l'entrée dans le trip : son titre, qui s'efface de lui-même. Par
        // trip, pour rejouer l'animation si on en ouvre un autre.
        TripTitleBanner(
          key: ValueKey('title_${mode.tripId}'),
          tripId: mode.tripId,
          // Passe sous la barre d'auteur quand il y en a une.
          topOffset: hideChrome || !mode.readOnly ? 0 : TripAuthorBar.clearance,
        ),
      ],
    );
  }
}
