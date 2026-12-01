import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_store.dart';
import 'package:vamos_cartographie/ui_kit/inputs/options_menu_button.dart';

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

    // Même boîte que les autres menus d'options : arrondie, et ouverte par
    // une animation.
    return PopupMenuButton<void>(
      tooltip: 'Changer le statut',
      padding: EdgeInsets.zero,
      offset: const Offset(0, 40),
      clipBehavior: Clip.antiAlias,
      shape: optionsMenuShape,
      popUpAnimationStyle: optionsMenuAnimation,
      itemBuilder: (_) => [
        for (final choice in TripStatus.values)
          PopupMenuItem<void>(
            onTap: () => _set(ref, choice),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(_face(choice).$1),
              title: Text(choice.label),
              trailing: choice == status ? const Icon(Icons.check) : null,
            ),
          ),
        // Revenir à « rien dit » : un voyage qu'on ne sait plus situer ne doit
        // pas rester coincé sur un état choisi par erreur.
        if (status != null)
          PopupMenuItem<void>(
            onTap: () => _set(ref, null),
            child: const ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.remove),
              title: Text('Aucun'),
            ),
          ),
      ],
      child: _Chip(icon: icon, label: label, showsArrow: true),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    this.showsArrow = false,
  });

  final IconData icon;
  final String label;

  /// La flèche ne s'affiche que si l'on peut changer le statut : sinon elle
  /// promettrait un menu qui n'existe pas.
  final bool showsArrow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onSecondaryContainer;

    // Pas d'InkWell ici : quand la pastille ouvre un menu, c'est le bouton
    // qui l'entoure qui prend l'appui, et deux surfaces tactiles empilées se
    // disputeraient le geste.
    return Material(
      color: theme.colorScheme.secondaryContainer,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(10, 6, showsArrow ? 6 : 12, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: onColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: onColor),
            ),
            if (showsArrow)
              Icon(Icons.arrow_drop_down, size: 18, color: onColor),
          ],
        ),
      ),
    );
  }
}
