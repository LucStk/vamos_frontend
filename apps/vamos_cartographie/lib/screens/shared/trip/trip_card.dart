import 'package:material_ui/material_ui.dart';
import 'package:stored_file_application/stored_file_application.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_header.dart';
import 'package:vamos_cartographie/screens/shared/trip/trip_status_button.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// La carte d'un voyage : sa couverture, son titre, et ce qui le décrit.
///
/// La même partout : les bibliothèques d'un profil, et la grille de l'Atlas et
/// de la Découverte (`TripGridCard`), qui y met ses propres [details]. En [compact], une ligne basse sans image.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.tripSummary,
    required this.onTap,
    this.onDelete,
    this.onRemoveFavorite,
    this.details,
    this.badge,
    this.action,
    this.compact = false,
  });

  final TripSummary tripSummary;
  final VoidCallback onTap;

  /// Supprimer le voyage (propriétaire). null → l'entrée n'est pas proposée.
  final VoidCallback? onDelete;

  /// Retirer le voyage des favoris (bibliothèque de favoris). null → l'entrée
  /// n'est pas proposée. Sans aucune des deux, la carte n'a pas de menu.
  final VoidCallback? onRemoveFavorite;

  /// Sous le titre, à la place de la date et de la description.
  final Widget? details;

  /// Posés sur la couverture, à gauche et à droite ; aux deux bouts de la
  /// ligne en [compact].
  final Widget? badge;
  final Widget? action;

  /// Une ligne de toute la largeur et de [rowHeight], sans image.
  final bool compact;

  /// Deux lignes de texte, à la taille choisie dans les réglages.
  static double rowHeight(BuildContext context) =>
      12 + MediaQuery.textScalerOf(context).scale(44);

  /// L'air entre deux lignes.
  static const rowSpacing = 6.0;

  /// Première image sans erreur, remote ou patch. null → placeholder.
  StoredFileFields? get _cover =>
      tripSummary.storedFiles.where((f) => !f.hasError).firstOrNull;

  Future<void> _confirmDelete(BuildContext context) async {
    final title = tripSummary.trip.title;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          title.isEmpty
              ? context.l10n.tripDeleteUntitledTitle
              : context.l10n.tripDeleteTitle(title),
        ),
        content: Text(context.l10n.tripDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) onDelete?.call();
  }

  Widget _menu(BuildContext context) => _TripCardMenu(
    onPhoto: !compact,
    // Son propriétaire, qui peut le supprimer, en change aussi le statut.
    onChangeStatus: onDelete == null
        ? null
        : () => showTripStatusPicker(context, tripSummary.trip),
    onDelete: onDelete == null ? null : () => _confirmDelete(context),
    onRemoveFavorite: onRemoveFavorite,
  );

  Widget _row(BuildContext context) {
    final theme = Theme.of(context);
    final trip = tripSummary.trip;
    final date = trip.date;
    final description = trip.description.trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusM)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 4),
          child: Row(
            children: [
              if (badge case final badge?) ...[
                badge,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.title.isEmpty
                          ? context.l10n.tripUntitled
                          : trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.heading,
                    ),
                    details ??
                        Text(
                          [
                            if (date != null)
                              MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(date),
                            if (description.isNotEmpty)
                              description
                            else if (date == null)
                              context.l10n.tripNoDescription,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                  ],
                ),
              ),
              ?action,
              if (onDelete != null || onRemoveFavorite != null) _menu(context),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (compact) return _row(context);

    final theme = Theme.of(context);
    final trip = tripSummary.trip;
    final description = trip.description.trim();

    // Même cadre et même présentation que la fiche du voyage (InfoDialog) :
    // surface et coins de 20 ; la photo, puis le titre (son [TripHeader]), la
    // date en sous-titre et la description comme dans son aperçu.
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusSheet)),
      ),
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.radiusM),
                      child: _TripCover(cover: _cover),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TripHeader(
                          title: trip.title,
                          placeholder: context.l10n.tripUntitled,
                        ),
                        if (details case final details?)
                          details
                        else ...[
                          if (trip.date != null)
                            Text(
                              MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(trip.date!),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(height: 4),
                          description.isEmpty
                              ? Text(
                                  context.l10n.tripNoDescription,
                                  maxLines: 1,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              : Text(
                                  description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.prose,
                                ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (badge case final badge?)
            Positioned(top: 12, left: 12, child: badge),
          if (action case final action?)
            Positioned(top: 12, right: 12, child: action),
          if (onDelete != null || onRemoveFavorite != null)
            Positioned(top: 12, right: 12, child: _menu(context)),
        ],
      ),
    );
  }
}

/// Menu « ... ». Posé sur la couverture ([onPhoto]), il a un fond sombre
/// translucide pour rester lisible quelle que soit la photo.
class _TripCardMenu extends StatelessWidget {
  const _TripCardMenu({
    required this.onPhoto,
    this.onChangeStatus,
    this.onDelete,
    this.onRemoveFavorite,
  });

  final bool onPhoto;
  final VoidCallback? onChangeStatus;
  final VoidCallback? onDelete;
  final VoidCallback? onRemoveFavorite;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    return Material(
      color: onPhoto ? Colors.black38 : Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<void>(
        icon: Icon(
          Icons.more_horiz,
          size: 20,
          color: onPhoto ? Colors.white : null,
        ),
        tooltip: context.l10n.tripOptions,
        padding: EdgeInsets.zero,
        iconSize: 20,
        itemBuilder: (context) => [
          if (onRemoveFavorite case final remove?)
            PopupMenuItem<void>(
              onTap: remove,
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bookmark_remove_outlined),
                title: Text(context.l10n.favoriteRemove),
              ),
            ),
          if (onChangeStatus case final change?)
            PopupMenuItem<void>(
              // Le menu se referme d'abord : la boîte s'ouvre ensuite.
              onTap: () => Future(change),
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_outlined),
                title: Text(context.l10n.tripChangeStatus),
              ),
            ),
          if (onDelete case final delete?)
            PopupMenuItem<void>(
              onTap: delete,
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline, color: error),
                title: Text(
                  context.l10n.commonDelete,
                  style: TextStyle(color: error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TripCover extends StatelessWidget {
  const _TripCover({required this.cover});

  final StoredFileFields? cover;

  @override
  Widget build(BuildContext context) {
    // switch exhaustif sur la sealed class : un nouveau sous-type
    // casserait la compilation ici plutôt que de passer inaperçu.
    return switch (cover) {
      null => const _TripPlaceholder(),

      StoredFileRemoteModel(:final url) => Image.network(
        url,
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => const _TripPlaceholder(),
      ),

      StoredFilePatchModel(
        file: final localFile,
        :final status,
        :final sent,
        :final total,
      ) =>
        Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              localFile,
              fit: BoxFit.cover,
              cacheWidth: 400,
              errorBuilder: (_, _, _) => const _TripPlaceholder(),
            ),
            if (status == UploadStatus.uploading)
              Align(
                alignment: Alignment.bottomCenter,
                child: LinearProgressIndicator(
                  value: total > 0 ? sent / total : null,
                ),
              ),
          ],
        ),
    };
  }
}

class _TripPlaceholder extends StatelessWidget {
  const _TripPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.map_outlined, size: 40)),
    );
  }
}
