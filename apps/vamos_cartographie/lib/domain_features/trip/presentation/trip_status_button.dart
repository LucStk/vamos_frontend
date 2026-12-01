import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';

/// Où en est le voyage : prévu, en cours, terminé.
///
/// Le propriétaire le change d'un menu ; les autres le lisent. Un voyage dont
/// le statut n'a pas été dit n'affiche rien pour un lecteur — mieux que
/// « statut inconnu », qui occuperait la place sans rien apprendre.
class TripStatusButton extends ConsumerWidget {
  const TripStatusButton({
    super.key,
    required this.trip,
    this.editable = false,
  });

  final Trip trip;
  final bool editable;

  static (IconData, String) _face(TripStatus? status) => switch (status) {
    TripStatus.planned => (Icons.event_outlined, TripStatus.planned.label),
    TripStatus.ongoing => (Icons.explore_outlined, TripStatus.ongoing.label),
    TripStatus.finished => (Icons.flag_outlined, TripStatus.finished.label),
    null => (Icons.help_outline, 'Statut'),
  };

  void _set(WidgetRef ref, TripStatus? status) => ref
      .read(tripStoreProvider.notifier)
      .updateTrip(trip.copyWith(status: status));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = trip.status;
    final (icon, label) = _face(status);

    if (!editable) {
      if (status == null) return const SizedBox.shrink();
      return _Chip(icon: icon, label: label);
    }

    return MenuAnchor(
      menuChildren: [
        for (final choice in TripStatus.values)
          MenuItemButton(
            leadingIcon: Icon(_face(choice).$1),
            trailingIcon: choice == status ? const Icon(Icons.check) : null,
            onPressed: () => _set(ref, choice),
            child: Text(choice.label),
          ),
        // Revenir à « rien dit » : un voyage qu'on ne sait plus situer ne doit
        // pas rester coincé sur un état choisi par erreur.
        if (status != null)
          MenuItemButton(
            leadingIcon: const Icon(Icons.remove),
            onPressed: () => _set(ref, null),
            child: const Text('Aucun'),
          ),
      ],
      builder: (context, controller, _) => _Chip(
        icon: icon,
        label: label,
        onTap: controller.isOpen ? controller.close : controller.open,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onSecondaryContainer;
    const radius = BorderRadius.all(Radius.circular(16));

    return Material(
      color: theme.colorScheme.secondaryContainer,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.fromLTRB(10, 6, onTap == null ? 12 : 6, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: onColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(color: onColor),
              ),
              // La flèche ne s'affiche que si l'on peut changer le statut :
              // sinon elle promettrait un menu qui n'existe pas.
              if (onTap != null)
                Icon(Icons.arrow_drop_down, size: 18, color: onColor),
            ],
          ),
        ),
      ),
    );
  }
}
