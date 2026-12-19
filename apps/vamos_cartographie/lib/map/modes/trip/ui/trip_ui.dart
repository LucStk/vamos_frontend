// On passe en StatefulConsumerWidget pour pouvoir stocker l'état "isAtMin"
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/domain_features/domain_features.dart';
import 'package:vamos_cartographie/domain_features/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/map/entities/day/dialog/day_of_waypoint.dart';
import 'package:vamos_cartographie/domain_features/day/providers/day_providers.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/entities/day/dialog/day_info_dialog.dart';
import 'package:vamos_cartographie/map/entities/waypoint/dialog/waypoint_info_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_cursor_menu.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_edit_menus.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_notebook.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_selection_camera.dart';
import 'package:vamos_cartographie/map/modes/trip/ui/trip_top_bar.dart';
import 'package:vamos_cartographie/map/ui/shared/controls/map_style_button.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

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
    // qu'elle se pose ([_onSheetSettled]). Plus rien d'ouvert (une fiche
    // refermée) : la carte reprend tout le voyage, au-dessus du carnet. Sauf
    // pour un curseur qu'on vient de poser : la caméra va à lui.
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
              TripNotebookButton.clearance,
        ),
        keepZoom: zoomAlreadyChosenFor(ref, whole),
      );
    });

    // Un jour, un de ses morceaux et un waypoint sont des fiches sans croix
    // ni flèche :
    // - glissées de côté, elles passent à leur voisine : jour précédent ou
    //   suivant ; morceau précédent ou suivant sur la route (découpée par
    //   jours) ; étape précédente ou suivante (ordre des ancres) ;
    // - tirées vers le bas (leur barre, elle, règle leur taille), elles se
    //   ferment et l'on remonte d'un niveau, à la même taille :
    //   morceau ou étape → son jour (s'il y a des jours) ou le voyage, sans
    //   fiche ; jour → le voyage, sans fiche.
    final days = ref.watch(routeDaysProvider(mode.tripId));
    final hasDays = days.length > 1;
    VoidCallback select(MapObject object) => () => ref.applyTransition(
      Transition.set<MapObject>(selectionSlot, object),
    );
    VoidCallback goToDay(RouteDay day) =>
        select(MapDaySegment(tripId: mode.tripId, endsAt: day.endsAt));
    // Le voyage lui-même n'a plus de fiche : sa barre est en haut de
    // l'écran, son contenu dans le carnet.
    void toTrip() => ref.applyTransition(mode.closeSheet);

    Widget? dialog;
    switch (selected) {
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
          backLabel: hasDays && day != null
              ? context.l10n.backToDay
              : context.l10n.backToTrip,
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
          backLabel: context.l10n.backToTrip,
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
          backLabel: hasDays && day != null
              ? context.l10n.backToDay
              : context.l10n.backToTrip,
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
          backLabel: context.l10n.backToTrip,
          onPrevious: neighbour(i - 1),
          onNext: neighbour(i + 1),
          onSettle: _onSheetSettled,
        );
      default:
        break;
    }
    final infoOpen = dialog != null;
    // Un voyage qui n'a que son départ : on y trace, on déplace l'origine,
    // mais on n'y pose pas d'étape — il n'y a pas encore de route où
    // l'accrocher.
    final hasRoute = ref.watch(
      routeStoreProvider(
        mode.tripId,
      ).select((s) => s.route?.current.geometry.isNotEmpty ?? false),
    );

    // Le contenu du voyage : un lecteur le lit, son auteur le compose.
    final container = tripContainer(mode.tripId);
    final contentEmpty =
        mode.readOnly &&
        (ref.watch(contentBlocksProvider(container)).value?.isEmpty ?? false);
    void openNotebook() {
      if (!mode.readOnly) {
        showTripNotebookEditor(context, mode.tripId);
      } else if (contentEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.tripNoContentYet)),
          );
      } else {
        showContentStory(context, container: container);
      }
    }

    // Chaque enfant a sa clé : en retirer un (le carnet) ou en ajouter un
    // (dialog) ne décale pas les autres, dont l'état est conservé.
    return Stack(
      fit: StackFit.expand,
      children: [
        // En haut : le retour, la barre du voyage, la capsule de qui l'a
        // créé. En premier : une fiche à pleine hauteur passe par-dessus.
        KeyedSubtree(
          key: const ValueKey('top_bar'),
          child: TripTopBar(
            mode: mode,
            onBack: () => leaveTrip(context, ref, mode),
          ),
        ),
        // Une fiche ouverte, qui porte ses propres boutons.
        ?dialog,
        // Rien d'ouvert : en bas à gauche le carnet, et au-dessus de lui le
        // fond de carte ; en bas à droite (son voyage) l'édition. Pas pendant que le curseur est posé : son menu
        // porte alors les actions.
        if (cursor == null && !infoOpen)
          KeyedSubtree(
            key: const ValueKey('bottom'),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(TripNotebookButton.margin),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const MapStyleButton(showNetworks: false),
                        const SizedBox(height: 12),
                        TripNotebookButton(
                          tooltip: mode.readOnly
                              ? context.l10n.notebookRead
                              : context.l10n.notebookCompose,
                          onTap: openNotebook,
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (!mode.readOnly)
                      FloatingActionButton(
                        heroTag: null,
                        tooltip: context.l10n.tripEdit,
                        onPressed: () => ref.applyTransition(mode.edit),
                        child: const Icon(Icons.edit),
                      ),
                  ],
                ),
              ),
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

        KeyedSubtree(key: const ValueKey('menus'), child: TripEditMenus(mode)),
      ],
    );
  }
}
