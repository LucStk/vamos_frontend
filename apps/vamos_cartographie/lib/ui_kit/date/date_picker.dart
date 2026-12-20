import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class DatePicker extends StatelessWidget {
  final DateTime? date;
  final ValueChanged<DateTime?> onDateChanged;

  const DatePicker({
    super.key,
    required this.date,
    required this.onDateChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('fr', 'FR'),
    );

    // Si l'utilisateur choisit une date, on la renvoie au parent
    if (picked != null) {
      onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        // Bouton de sélection
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today, size: 16),
          label: Text(
            date != null
                ? context.l10n.shortDate(date!)
                : context.l10n.datePick,
            style: TextStyle(
              color: date != null
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurface.withValues(alpha : 0.5),
            ),
          ),
          onPressed: () => _pickDate(context),
        ),

        // Bouton de suppression (si une date existe)
        if (date != null) ...[
          const SizedBox(width: 8),
          IconButton.outlined(
            icon: const Icon(Icons.clear, size: 18),
            tooltip: context.l10n.dateClear,
            // On renvoie "null" pour signifier la suppression
            onPressed: () => onDateChanged(null),
            style: IconButton.styleFrom(
              padding: const EdgeInsets.all(6),
              minimumSize: const Size(32, 32),
            ),
          ),
        ],
      ],
    );
  }
}
