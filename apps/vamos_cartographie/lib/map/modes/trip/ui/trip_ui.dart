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
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/entities/day/dialog/day_info_dialog.dart';
import 'package:vamos_cartographie/map/entities/waypoint/dialog/waypoint_info_dialog.dart';
import 'package:vamos_cartographie/map/modes/shared/search_top_sheet.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_author_bar.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_chrome_visibility.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_cursor_menu.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_edit_menus.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_info_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_origin_panel.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_ready_dock.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_selection_camera.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/map/ui/shared/controls/map_control_button_shell.dart';

class TripReadyUi extends ConsumerStatefulWidget {
  const TripReadyUi(this.mode, {super.key});

  final TripReadyMode mode;

  @override
  ConsumerState<TripReadyUi> createState() => _TripReadyUiState();
}

class _TripReadyUiState extends ConsumerState<TripReadyUi> {
  TripReadyMode get mode => widget.mode;

  /// Une fiche s'est posée (ouverte, repliée, ou montre un autre contenu) en
  /// couvrant [covered] px du bas de l'écran : la caméra amène ce qu'elle
  /// montre dans la carte qui reste visible. Rien quand elle prend toute la
  /// hauteur : elle ne s'annonce pas.
  ///
  /// Le zoom n'est choisi qu'au premier cadrage d'une sélection. Replier ou
  /// déplier la fiche ensuite ne fait donc que du panoramique : l'utilisateur
  /// a pu dézoomer exprès pour voir l'objet à sa façon, manipuler la fiche ne
  /// doit pas le lui reprendre.
  void _onSheetSettled(double covered) {
    final selected = ref.read(modeSelectionProvider);
    frameSelection(
      ref,
      mode.tripId,
      selected,
      padding: selectionFramePadding(context, covered: covered),
      keepZoom: zoomAlreadyChosenFor(ref, selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(modeSelectionProvider);
    // Un curseur posé (propriétaire) : son panneau remplace le dock.
    final cursor = mode.readOnly
        ? null
        : ref.watch(modeSlotProvider(searchResultMarkerSlot));

    // Une fiche ouverte cadre elle-même ce qu'elle montre, à chaque fois
    // qu'elle se pose ([_onSheetSettled]). Plus rien d'ouvert (la fiche du
    // voyage repliée en bouton, une fiche refermée) : la carte reprend tout
    // le voyage, au-dessus du bouton. Sauf pour un curseur qu'on vient de
    // poser : la caméra va à lui.
    ref.listen(modeSelectionProvider, (previous, next) {
      if (next != null || previous == null) return;
      if (ref.read(modeSlotProvider(searchResultMarkerSlot)) != null) return;
      // Seules les sélections qui avaient ouvert un dialog (trip, jour,
      // morceau, étape) recadrent la caméra en se fermant. Un span de
      // mobilité ou un badge ne change pas la vue.
      if (previous is MapMobilitySpan) return;
      final whole = MapTrip(mode.tripId);
      frameSelection(
        ref,
        mode.tripId,
        whole,
        padding: selectionFramePadding(
          context,
          covered: MediaQuery.paddingOf(context).bottom +
              TripReadyDock.clearance,
        ),
        keepZoom: zoomAlreadyChosenFor(ref, whole),
      );
    });

    // Le voyage, un jour, un de ses morceaux et un waypoint sont des fiches
    // sans croix ni flèche :
    // - glissées de côté, elles passent à leur voisine : jour précédent ou
    //   suivant ; morceau précédent ou suivant sur la route (découpée par
    //   jours) ; étape précédente ou suivante (ordre des ancres) ;
    // - tirées vers le bas (leur barre, elle, règle leur taille), elles se
    //   ferment et l'on remonte d'un niveau, à la même taille :
    //   morceau ou étape → son jour (s'il y a des jours) ou la fiche du
    //   voyage ; jour → la fiche du voyage ; voyage → l'exploration.
    final days = ref.watch(routeDaysProvider(mode.tripId));
    final hasDays = days.length > 1;
    VoidCallback select(MapObject object) => () => ref.applyTransition(
      Transition.set<MapObject>(selectionSlot, object),
    );
    VoidCallback goToDay(RouteDay day) =>
        select(MapDaySegment(tripId: mode.tripId, endsAt: day.endsAt));
    // La fiche du voyage, au-dessus de tout le reste.
    void toTrip() => ref.applyTransition(mode.showInfo);

    Widget? dialog;
    switch (selected) {
      case MapTrip():
        dialog = TripInfoDialog(
          key: const ValueKey('trip_dialog'),
          mode: mode,
          // Tirée vers le bas : on quitte le voyage, qui reste en avant.
          onClose: () => ref.applyTransition(mode.toExplore),
          onSettle: _onSheetSettled,
        );
      case MapWaypoint(:final id):
        final waypoint = ref.watch(waypointProvider(mode.tripId, id));
        final day = dayOfWaypoint(waypoint, days);
        // Les étapes dans l'ordre de leurs ancres sur la route.
        final ordered = [
          for (final w in ref.watch(allWaypointIdsProvider(mode.tripId)))
            (
              id: w,
              at: ref.watch(
                waypointProvider(
                  mode.tripId,
                  w,
                ).select((x) => x.anchorPosition),
              ),
            ),
        ]..sort((a, b) => a.at.compareTo(b.at));
        final i = ordered.indexWhere((w) => w.id == id);
        VoidCallback? neighbour(int at) =>
            i < 0 || at < 0 || at >= ordered.length
            ? null
            : select(MapWaypoint(tripId: mode.tripId, id: ordered[at].id));
        dialog = WaypointInfoDialog(
          key: const ValueKey('waypoint_dialog'),
          mode: mode,
          id: id,
          onClose: hasDays && day != null ? goToDay(day) : toTrip,
          backLabel: hasDays && day != null ? 'Jour' : 'Voyage',
          onPrevious: neighbour(i - 1),
          onNext: neighbour(i + 1),
          onSettle: _onSheetSettled,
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
          onClose: toTrip,
          backLabel: 'Voyage',
          onPrevious: previous == null ? null : goToDay(previous),
          onNext: next == null ? null : goToDay(next),
          onSettle: _onSheetSettled,
        );
      case MapDayRun(:final endsAt, :final spanId):
        // Les morceaux de toute la route, jour après jour : un même tronçon
        // de mobilité coupé par une halte en fait deux.
        final runs = [
          for (final d in days)
            for (final r
                in ref.watch(dayRunsProvider(mode.tripId, d.endsAt))?.runs ??
                    const <MobilityRun>[])
              MapDayRun(
                tripId: mode.tripId,
                endsAt: d.endsAt,
                spanId: r.mobilityId,
              ),
        ];
        final i = runs.indexWhere(
          (r) => r.endsAt == endsAt && r.spanId == spanId,
        );
        VoidCallback? neighbour(int at) =>
            i < 0 || at < 0 || at >= runs.length ? null : select(runs[at]);
        final day = days.where((d) => d.endsAt == endsAt).firstOrNull;
        dialog = DayInfoDialog(
          key: const ValueKey('day_dialog'),
          mode: mode,
          endsAt: endsAt,
          spanId: spanId,
          onClose: hasDays && day != null ? goToDay(day) : toTrip,
          backLabel: hasDays && day != null ? 'Jour' : 'Voyage',
          onPrevious: neighbour(i - 1),
          onNext: neighbour(i + 1),
          onSettle: _onSheetSettled,
        );
      // Sans jours, la route n'est découpée qu'en sections de mobilité : en
      // toucher une ouvre la même fiche de morceau, celle du jour unique
      // implicite (endsAt null). Les voisines sont les sections dans l'ordre
      // de la route, et le retour remonte au voyage, faute de jour.
      case MapMobilitySpan(:final id) when !hasDays:
        final spans = ref.watch(mobilitySpansProvider(mode.tripId));
        final i = spans.indexWhere((s) => s.id == id);
        VoidCallback? neighbour(int at) => i < 0 || at < 0 || at >= spans.length
            ? null
            : select(MapMobilitySpan(tripId: mode.tripId, id: spans[at].id));
        dialog = DayInfoDialog(
          key: const ValueKey('day_dialog'),
          mode: mode,
          endsAt: null,
          spanId: id,
          onClose: toTrip,
          backLabel: 'Voyage',
          onPrevious: neighbour(i - 1),
          onNext: neighbour(i + 1),
          onSettle: _onSheetSettled,
        );
      default:
        break;
    }
    final infoOpen = dialog != null;
    final title = ref.watch(
      tripRequiredProvider(mode.tripId).select((t) => t.title),
    );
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
        // Son voyage : le crayon mène à l'édition du tracé, sur tous les
        // écrans du voyage. En premier : la recherche dépliée ou une fiche
        // à pleine hauteur passent par-dessus.
        if (!mode.readOnly)
          KeyedSubtree(
            key: const ValueKey('edit'),
            child: SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: MapControlButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Modifier le tracé',
                    onPressed: () {
                      // La fiche ouverte se rouvrira à la même hauteur en
                      // revenant de l'édition.
                      if (ref.read(modeSelectionProvider) != null) {
                        keepInfoDialogHeightForReturn();
                      }
                      ref.applyTransition(mode.edit);
                    },
                  ),
                ),
              ),
            ),
          ),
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
        // Rien d'ouvert : la fiche du voyage, repliée en bouton. Pas pendant
        // que le curseur est posé : son menu porte alors les actions.
        if (cursor == null && !infoOpen)
          KeyedSubtree(
            key: const ValueKey('dock'),
            child: TripReadyDock(
              title: title,
              onOpen: () => ref.applyTransition(mode.showInfo),
            ),
          ),
        // Le curseur posé : son menu, au-dessus de lui. Toucher la carte dans
        // le vide, ou le retour, le retire.
        if (cursor != null)
          KeyedSubtree(
            key: const ValueKey('cursor'),
            child: TripCursorMenu(
              tripId: mode.tripId,
              cursor: cursor,
              hasRoute: hasRoute,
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
      ],
    );
  }
}
