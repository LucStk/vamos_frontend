import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';
import 'package:vamos_cartographie/data/trip/content/injection/content_providers.dart';
import 'package:vamos_cartographie/screens/shared/content/content_blocks_view.dart';
import 'package:vamos_cartographie/screens/shared/content/content_carousel_picker.dart';
import 'package:vamos_cartographie/data/trip/day/injection/run_note_providers.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_store.dart';
import 'package:vamos_cartographie/screens/map/entities/day/dialog/day_stats.dart';
import 'package:vamos_cartographie/screens/map/entities/day/dialog/run_elevation_section.dart';
import 'package:vamos_cartographie/screens/map/entities/day/sheet_pages/run_stats.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog_header.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog_subtitle.dart';
import 'package:vamos_cartographie/ui_kit/inputs/inline_editable_text.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/ui_kit/views/post_it.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// La fiche d'un jour, en dialog, ou celle d'un de ses morceaux quand
/// [spanId] est donné. Même cadre que la fiche du voyage ([InfoDialog]) ; un
/// seul widget pour les deux, afin que passer du jour à son morceau ne
/// referme ni ne rouvre le dialog.
///
/// [endsAt] : la halte qui termine la journée ; null pour la dernière.
///
/// Glissée de côté, elle passe au jour (ou au morceau) précédent ou suivant ;
/// tirée tout en bas, elle se ferme ([onClose] : on remonte d'un niveau).
class DayInfoDialog extends ConsumerStatefulWidget {
  const DayInfoDialog({
    super.key,
    required this.mode,
    required this.endsAt,
    required this.onClose,
    required this.backLabel,
    this.spanId,
    this.onPrevious,
    this.onNext,
    this.onSettle,
  });

  final TripReadyMode mode;
  final WaypointId? endsAt;
  final SpanId? spanId;
  final VoidCallback onClose;

  /// Voir [InfoDialog.backLabel] : le niveau où mène [onClose].
  final String backLabel;

  /// Le jour (ou le morceau) précédent, suivant : null quand il n'y en a pas.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Voir [InfoDialog.onSettle].
  final ValueChanged<double>? onSettle;

  @override
  ConsumerState<DayInfoDialog> createState() => _DayInfoDialogState();
}

class _DayInfoDialogState extends ConsumerState<DayInfoDialog> {
  TripId get _tripId => widget.mode.tripId;
  bool get _editable => !widget.mode.readOnly;

  @override
  void initState() {
    super.initState();
    _loadFinalNote();
  }

  @override
  void didUpdateWidget(DayInfoDialog old) {
    super.didUpdateWidget(old);
    if (old.endsAt != widget.endsAt) _loadFinalNote();
  }

  /// La note de la dernière journée n'est pas chargée avec les waypoints.
  void _loadFinalNote() {
    if (widget.endsAt != null) return;
    // Après le build : charger modifie un provider.
    Future.microtask(() {
      if (!mounted) return;
      ref.read(waypointStoreProvider(_tripId).notifier).loadFinalDayNote();
    });
  }

  @override
  Widget build(BuildContext context) {
    final spanId = widget.spanId;
    return spanId == null ? _buildDay() : _buildRun(spanId);
  }

  // -------------------------------------------------------------- Jour

  DayNote? _watchNote() => widget.endsAt == null
      ? ref.watch(waypointStoreProvider(_tripId).select((s) => s.finalDayNote))
      : ref.watch(
          waypointProvider(
            _tripId,
            widget.endsAt!,
          ).select((w) => w.stay?.noteAt(0)),
        );

  /// Enregistre le titre de la journée. Son corps est dans les blocs de
  /// contenu, qui s'écrivent par leurs propres mutations.
  Future<Failure?> _saveDayTitle(String title) async {
    final editor = ref.read(waypointStoreProvider(_tripId).notifier);
    final result = widget.endsAt == null
        ? await editor.setFinalDayTitle(title: title)
        : await editor.setStayDayTitle(widget.endsAt!, 0, title: title);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  /// La halte qui termine la journée montrée. Null a deux sens : la dernière
  /// journée (pas de halte), ou une halte que le serveur ne connaît pas encore
  /// — [_stayKnown] les départage.
  StayId? get _stayId =>
      ref.watch(stayIdProvider((_tripId, widget.endsAt)));

  bool get _stayKnown => widget.endsAt == null || _stayId != null;

  /// Voir [InfoDialog.hasContent].
  bool? _watchHasContent(ContentContainer container) => _stayKnown
      ? watchHasContent(ref, container, editable: _editable)
      : false;

  Widget _buildDay() {
    final number = ref.watch(
      routeDayProvider(_tripId, widget.endsAt).select((d) => d?.number),
    );
    final dayLabel = number == null
        ? context.l10n.dayUnnumbered
        : context.l10n.dayNumbered(number);
    final note = _watchNote();
    final title = note?.title.trim() ?? '';
    final stats = watchDayStats(ref, _tripId, widget.endsAt);
    final theme = Theme.of(context);
    final container = dayContainer(_tripId, stayId: _stayId);

    return InfoDialog(
      key: kSelectionDialogKey,
      notebook: true,
      hasContent: _watchHasContent(container),
      onClose: widget.onClose,
      onPrevious: widget.onPrevious,
      onNext: widget.onNext,
      previousLabel: context.l10n.dayPrevious,
      nextLabel: context.l10n.dayNext,
      backLabel: widget.backLabel,
      onSettle: widget.onSettle,
      contentKey: (widget.endsAt, null),
      // Sous le titre : le jour, sa distance et la mobilité qui y domine,
      // comme la fiche d'un morceau porte la sienne.
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InlineEditableText(
            text: title,
            placeholder: dayLabel,
            canEdit: _editable,
            onSave: _saveDayTitle,
            style: theme.textTheme.heading,
          ),
          InfoDialogSubtitle(
            values: [
              // Quand la journée n'a pas de titre, son numéro en tient lieu :
              // le répéter dessous ne dirait rien de plus.
              if (title.isNotEmpty) dayLabel,
              if (stats.distanceM > 0)
                formatDistance(context.l10n, stats.distanceM),
            ],
            mobility: stats.byMobility.isEmpty
                ? null
                : stats.byMobility.first.mobility,
          ),
        ],
      ),
      sections: [
        _Content(
          container: container,
          editable: _editable,
          available: _stayKnown,
          notebook: true,
        ),
      ],
    );
  }

  // ----------------------------------------------------------- Morceau

  Widget _buildRun(SpanId spanId) {
    final key = (tripId: _tripId, endsAt: widget.endsAt, spanId: spanId);
    final stats = watchRunStats(ref, key);
    final note = ref.watch(runNoteProvider(key));
    final number = ref.watch(
      routeDayProvider(_tripId, widget.endsAt).select((d) => d?.number),
    );
    final style = stats?.mobility.display;
    final title = note?.title.trim() ?? '';
    final theme = Theme.of(context);
    final container = runContainer(_tripId, stayId: _stayId, spanId: spanId);

    // Comme pour la journée : seul le titre s'écrit ici.
    Future<Failure?> saveTitle(String newTitle) async {
      final result = await saveRunTitle(ref, key, title: newTitle);
      return result.fold<Failure?>((failure) => failure, (_) => null);
    }

    return InfoDialog(
      key: kSelectionDialogKey,
      // Le jaune est celui des étapes. Rose et non bleu : l'icône et le profil
      // d'altitude du vélo sont bleus.
      postIt: PostIt.pink,
      hasContent: _watchHasContent(container),
      onClose: widget.onClose,
      onPrevious: widget.onPrevious,
      onNext: widget.onNext,
      previousLabel: context.l10n.legPrevious,
      nextLabel: context.l10n.legNext,
      backLabel: widget.backLabel,
      onSettle: widget.onSettle,
      contentKey: (widget.endsAt, spanId),
      header: InfoDialogHeader(
        leading: style == null
            ? null
            : Icon(style.icon, color: style.color, size: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InlineEditableText(
              text: title,
              placeholder: style?.label(context.l10n) ?? context.l10n.leg,
              canEdit: _editable && stats != null,
              onSave: saveTitle,
              style: theme.textTheme.heading,
            ),
            Text(
              [
                if (number != null) context.l10n.dayNumbered(number),
                if (title.isNotEmpty && style != null) style.label(context.l10n),
                if (stats != null) formatDistance(context.l10n, stats.distanceM),
              ].join(' · '),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      sections: [
        if (stats == null)
          Text(
            context.l10n.legGone,
            style: theme.textTheme.bodyMedium,
          )
        else ...[
          if (insightsMobilities.contains(stats.mobility))
            RunElevationSection(runKey: key, color: style!.color),
          _Content(
            container: container,
            editable: _editable,
            available: _stayKnown,
          ),
        ],
      ],
    );
  }
}

/// Le contenu de la journée ou du morceau : photos et notes mêlées, dans
/// l'ordre choisi par l'éditeur. Il compose dans un carrousel réordonnable, le
/// lecteur parcourt la suite.
///
/// [notebook] : la journée se montre comme le carnet du voyage, ses blocs les
/// uns sous les autres, à lire ou à composer sur place.
///
/// [available] faux quand la halte qui identifie la journée vient d'être
/// créée : le serveur ne lui a pas encore donné d'identifiant, et écrire
/// maintenant attacherait le contenu à la dernière journée.
class _Content extends StatelessWidget {
  const _Content({
    required this.container,
    required this.editable,
    required this.available,
    this.notebook = false,
  });

  final ContentContainer container;
  final bool editable;
  final bool available;
  final bool notebook;

  @override
  Widget build(BuildContext context) {
    if (!available) {
      final theme = Theme.of(context);
      return Text(
        context.l10n.contentAvailableAfterStay,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    if (notebook) {
      // Un sliver, dans la colonne de la fiche : c'est elle qui défile.
      return CustomScrollView(
        key: const ValueKey('content_notebook'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          ContentNotebook(
            container: container,
            editable: editable,
            emptyHint: context.l10n.contentEmpty,
          ),
        ],
      );
    }
    return editable
        ? ContentCarouselPicker(
            key: const ValueKey('content_picker'),
            container: container,
          )
        : ContentBlocksView(
            key: const ValueKey('content_blocks'),
            container: container,
          );
  }
}
