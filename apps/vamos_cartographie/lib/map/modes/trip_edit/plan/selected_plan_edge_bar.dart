import 'package:material_ui/material_ui.dart';

/// La mini-barre d'une portion de tracé désignée, au-dessus de la barre
/// d'outils : la supprimer, ou renoncer à la désigner.
class SelectedPlanEdgeBar extends StatelessWidget {
  const SelectedPlanEdgeBar({
    super.key,
    required this.onDelete,
    required this.onCancel,
  });

  final VoidCallback onDelete;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: onDelete,
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Supprimer'),
          ),
          TextButton.icon(
            onPressed: onCancel,
            icon: const Icon(Icons.close),
            label: const Text('Annuler'),
          ),
        ],
      ),
    );
  }
}
