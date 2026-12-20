import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class CancelButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const CancelButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      // style: FilledButton.styleFrom(backgroundColor: Colors.red),
      // icon: const Icon(Icons.delete_outline, size: 16),
      label: Text(context.l10n.commonCancel),
    );
  }
}
