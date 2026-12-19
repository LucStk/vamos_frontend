import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// L'icône et le nom d'un statut.
(IconData, String) _face(AppLocalizations l10n, TripStatus status) =>
    switch (status) {
      TripStatus.planned => (Icons.event_outlined, l10n.tripStatus(status)),
      TripStatus.ongoing => (Icons.explore_outlined, l10n.tripStatus(status)),
      TripStatus.finished => (Icons.flag_outlined, l10n.tripStatus(status)),
    };

/// Où en est le voyage, en pastille.
///
/// Pour un lecteur, seulement s'il est prévu ou en cours : terminé ou non
/// dit, rien, c'est l'état ordinaire d'un voyage qu'on lit. Pour son
/// propriétaire ([onTap]), toujours là, avec une flèche : l'appui ouvre le
/// choix du statut ([showTripStatusPicker]).
class TripStatusBadge extends StatelessWidget {
  const TripStatusBadge({super.key, required this.status, this.onTap});

  final TripStatus? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = this.status;
    if (onTap == null && (status == null || status == TripStatus.finished)) {
      return const SizedBox.shrink();
    }
    final (icon, label) = status == null
        ? (Icons.flag_outlined, context.l10n.tripStatusLabel)
        : _face(context.l10n, status);
    return _Chip(icon: icon, label: label, onTap: onTap);
  }
}

/// Le choix du statut de [trip] : prévu, en cours, terminé, ou aucun. Un
/// choix l'enregistre et referme la boîte.
Future<void> showTripStatusPicker(BuildContext context, Trip trip) =>
    showDialog<void>(
      context: context,
      builder: (_) => _StatusPicker(trip: trip),
    );

class _StatusPicker extends ConsumerWidget {
  const _StatusPicker({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void choose(TripStatus? status) {
      if (status != trip.status) {
        ref
            .read(tripStoreProvider.notifier)
            .updateTrip(trip.copyWith(status: status));
      }
      Navigator.of(context).pop();
    }

    Widget option(TripStatus? status) {
      final (icon, label) = status == null
          ? (Icons.remove, context.l10n.tripStatusNone)
          : _face(context.l10n, status);
      return ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: status == trip.status ? const Icon(Icons.check) : null,
        onTap: () => choose(status),
      );
    }

    return SimpleDialog(
      title: Text(context.l10n.tripStatusTitle),
      children: [
        for (final status in TripStatus.values) option(status),
        // Revenir à « rien dit » : un voyage qu'on ne sait plus situer ne doit
        // pas rester coincé sur un état choisi par erreur.
        option(null),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;

  /// Le statut se change d'un appui : la flèche le promet.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onSecondaryContainer;

    return Material(
      elevation: 2,
      color: theme.colorScheme.secondaryContainer,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, 3, onTap == null ? 10 : 4, 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: onColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: onColor),
              ),
              if (onTap != null)
                Icon(Icons.arrow_drop_down, size: 16, color: onColor),
            ],
          ),
        ),
      ),
    );
  }
}
