import 'package:dartz/dartz.dart' hide State;
import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';
import 'package:vamos_cartographie/data/trip/content/injection/content_providers.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/data/trip/waypoint/injection/waypoint_store.dart';
import 'package:vamos_cartographie/screens/shared/waypoint/set_waypoint_stay.dart';
import 'package:vamos_cartographie/screens/shared/waypoint/waypoint_kind_display.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:vamos_cartographie/screens/map/entities/waypoint/menus/waypoint_kind_menu.dart';
import 'package:vamos_cartographie/screens/map/entities/waypoint/sheet_pages/overview/waypoint_overview_viewer.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog_header.dart';
import 'package:vamos_cartographie/ui_kit/inputs/inline_editable_text.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// La fiche d'un waypoint, en dialog : même cadre que celles du voyage et du
/// jour ([InfoDialog]), à hauteur partielle pour garder la carte visible.
///
/// En-tête : sa catégorie et sa fin d'étape (modifiables par le propriétaire,
/// depuis le même bouton) et son titre (modifiable en place). À droite du
/// titre, sa suppression. Glissée de côté, elle passe
/// à l'étape précédente ou suivante (ordre des ancres) ; tirée tout en bas,
/// elle se ferme ([onClose] : on remonte d'un niveau).
///
/// Ouverte, elle rend l'étape et son ancre manipulables sur la carte, sans
/// bouton pour cela. Un déplacement ne part pas tout seul : son pied demande
/// alors de le confirmer ou d'y renoncer.
class WaypointInfoDialog extends ConsumerWidget {
  const WaypointInfoDialog({
    super.key,
    required this.mode,
    required this.id,
    required this.onClose,
    required this.backLabel,
    this.onPrevious,
    this.onNext,
    this.onSettle,
  });

  final TripReadyMode mode;
  final WaypointId id;
  final VoidCallback onClose;

  /// Voir [InfoDialog.backLabel] : le niveau où mène [onClose].
  final String backLabel;

  /// L'étape précédente, suivante sur la route : null quand il n'y en a pas.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Voir [InfoDialog.onSettle].
  final ValueChanged<double>? onSettle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tripId = mode.tripId;
    final editable = !mode.readOnly;
    final waypoint = ref.watch(waypointProvider(tripId, id));
    final style = waypoint.display;

    final subtitle = [
      if (waypoint.stay != null) context.l10n.waypointKindStay,
      if (waypoint.kind != null) waypoint.kind.display.label(context.l10n),
    ].join(' · ');

    // Position posée du doigt et pas encore envoyée : le pied de la fiche
    // demande confirmation. L'étape et son ancre se manipulent sans bouton,
    // dès que la fiche est ouverte.
    final pending = ref.watch(modeSlotProvider(pendingWaypointSlot)) == id;

    return InfoDialog(
      key: kSelectionDialogKey,
      hasContent: watchHasContent(
        ref,
        waypointContainer(tripId, id),
        editable: editable,
      ),
      onClose: onClose,
      actions: [
        if (editable)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: context.l10n.waypointDelete,
            visualDensity: VisualDensity.compact,
            onPressed: () => ref.applyTransition(mode.removeWaypoint(id)),
          ),
      ],
      footer: pending
          ? _PendingPositionBar(
              onCancel: () => ref.applyTransition(mode.cancelWaypoint(id)),
              onConfirm: () => ref.applyTransition(mode.confirmWaypoint(id)),
            )
          : null,
      onPrevious: onPrevious,
      onNext: onNext,
      previousLabel: context.l10n.waypointPrevious,
      nextLabel: context.l10n.waypointNext,
      backLabel: backLabel,
      onSettle: onSettle,
      contentKey: id,
      header: InfoDialogHeader(
        // Le propriétaire change la catégorie d'ici ; les autres la voient.
        leading: editable
            ? WaypointKindMenu(
                selected: waypoint.kind,
                stay: waypoint.stay != null,
                buttonSize: 32,
                onChanged: (kind) => _remembered(
                  ref,
                  tripId,
                  waypoint.id,
                  () => ref
                      .read(waypointStoreProvider(tripId).notifier)
                      .updateKind(waypoint, kind),
                ),
                onStayChanged: (on) => setWaypointStay(
                  context,
                  ref,
                  tripId: tripId,
                  waypointId: waypoint.id,
                  on: on,
                ),
              )
            : CircleAvatar(
                radius: 16,
                backgroundColor: style.color,
                child: Icon(style.icon, size: 18, color: Colors.white),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InlineEditableText(
              text: waypoint.title,
              placeholder: style.label(context.l10n),
              canEdit: editable,
              onSave: (title) async {
                _remembered(
                  ref,
                  tripId,
                  waypoint.id,
                  () => ref
                      .read(waypointStoreProvider(tripId).notifier)
                      .updateTitle(waypoint, title),
                );
                return null;
              },
              style: theme.textTheme.heading,
            ),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      sections: [
        WaypointOverviewViewer(
          tripId: tripId,
          waypoint: waypoint,
          editable: editable,
        ),
      ],
    );
  }
}

/// Le pied de la fiche quand la position de l'étape (ou celle de son ancre)
/// a été posée du doigt : rien n'est parti au serveur tant que l'un des deux
/// boutons n'a pas été touché.
/// Fait [write] sur l'étape [id], et retient le changement pour Annuler.
///
/// L'avant est ce que le serveur connaissait : lu avant que [write] ne
/// pose son changement à l'écran.
void _remembered(
  WidgetRef ref,
  TripId tripId,
  WaypointId id,
  Future<Either<Failure, WaypointRemoteModel>> Function() write,
) async {
  final before = ref
      .read(waypointStoreProvider(tripId))
      .waypointStore
      .get(id)
      ?.serverValue;
  final result = await write();
  result.fold((_) {}, (after) {
    if (before != null) {
      ref.read(tripHistoryProvider(tripId).notifier).recordWaypoint(before, after);
    }
  });
}

class _PendingPositionBar extends StatelessWidget {
  const _PendingPositionBar({required this.onCancel, required this.onConfirm});

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.newPosition,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        TextButton(onPressed: onCancel, child: Text(context.l10n.commonCancel)),
        const SizedBox(width: 8),
        FilledButton(onPressed: onConfirm, child: Text(context.l10n.commonConfirm)),
      ],
    ),
  );
}
