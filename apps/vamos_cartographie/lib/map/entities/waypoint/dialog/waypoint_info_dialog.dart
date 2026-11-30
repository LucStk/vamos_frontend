import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/waypoint/injection/waypoint_queries.dart';
import 'package:vamos_cartographie/domain_features/waypoint/injection/waypoint_store.dart';
import 'package:vamos_cartographie/domain_features/waypoint/presentation/waypoint_kind_display.dart';
import 'package:vamos_cartographie/map/entities/common/stats/stats_list.dart';
import 'package:vamos_cartographie/map/entities/day/sheet_pages/run_stats.dart'
    show lengthBetween;
import 'package:vamos_cartographie/map/entities/waypoint/menus/waypoint_kind_menu.dart';
import 'package:vamos_cartographie/map/entities/waypoint/sheet_pages/overview/waypoint_overview_viewer.dart';
import 'package:vamos_cartographie/map/entities/waypoint/sheet_pages/stats/waypoint_stats.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog.dart';
import 'package:vamos_cartographie/map/ui/chrome/dialog/info_dialog_header.dart';
import 'package:vamos_cartographie/ui_kit/inputs/inline_editable_text.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

/// La fiche d'un waypoint, en dialog : même cadre que celles du voyage et du
/// jour ([InfoDialog]), à hauteur partielle pour garder la carte visible.
///
/// En-tête : sa catégorie (modifiable par le propriétaire) et son titre
/// (modifiable en place). Onglets : aperçu (photos, description, fin d'étape)
/// et détails. À droite du titre, le déplacement de l'étape. Glissée de
/// côté, elle passe à l'étape précédente ou suivante (ordre des ancres) ;
/// tirée tout en bas, elle se ferme ([onClose] : on remonte d'un niveau).
class WaypointInfoDialog extends ConsumerWidget {
  const WaypointInfoDialog({
    super.key,
    required this.mode,
    required this.id,
    required this.onClose,
    required this.backLabel,
    this.onPrevious,
    this.onNext,
    this.onMove,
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

  /// Déplacer l'étape (propriétaire) ; null : pas de bouton.
  final VoidCallback? onMove;

  /// Voir [InfoDialog.onSettle].
  final ValueChanged<double>? onSettle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tripId = mode.tripId;
    final editable = !mode.readOnly;
    final waypoint = ref.watch(waypointProvider(tripId, id));
    final style = waypoint.display;
    final geometry = ref.watch(
      routeStoreProvider(tripId).select((s) => s.route?.current.geometry),
    );
    final distanceFromStart = geometry == null || geometry.length < 2
        ? null
        : lengthBetween(geometry, 0, waypoint.anchorPosition);

    final subtitle = [
      if (waypoint.stay != null) 'Halte',
      if (waypoint.kind != null) waypoint.kind.display.label,
    ].join(' · ');

    return InfoDialog(
      key: kSelectionDialogKey,
      onClose: onClose,
      actions: [
        if (onMove != null)
          IconButton(
            // Pas un crayon : le titre, juste à côté, a déjà le sien.
            icon: const Icon(Icons.open_with),
            tooltip: 'Déplacer l’étape',
            visualDensity: VisualDensity.compact,
            onPressed: onMove,
          ),
      ],
      onPrevious: onPrevious,
      onNext: onNext,
      previousLabel: 'Étape précédente',
      nextLabel: 'Étape suivante',
      backLabel: backLabel,
      onSettle: onSettle,
      contentKey: id,
      header: InfoDialogHeader(
        // Le propriétaire change la catégorie d'ici ; les autres la voient.
        leading: editable
            ? WaypointKindMenu(
                selected: waypoint.kind,
                buttonSize: 32,
                onChanged: (kind) => ref
                    .read(waypointStoreProvider(tripId).notifier)
                    .updateKind(waypoint, kind),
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
              placeholder: style.label,
              canEdit: editable,
              onSave: (title) async {
                ref
                    .read(waypointStoreProvider(tripId).notifier)
                    .updateTitle(waypoint, title);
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
      pages: [
        InfoDialogPage(
          label: 'Aperçu',
          icon: Icons.photo_library_outlined,
          selectedIcon: Icons.photo_library,
          child: WaypointOverviewViewer(
            tripId: tripId,
            waypoint: waypoint,
            editable: editable,
          ),
        ),
        InfoDialogPage(
          label: 'Détails',
          icon: Icons.info_outline,
          selectedIcon: Icons.info,
          child: StatsList(
            stats: waypointStatsOf(
              waypoint,
              distanceFromStartM: distanceFromStart,
            ),
          ),
        ),
      ],
    );
  }
}
