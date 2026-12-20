import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class ConfirmButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  /// Par défaut « Confirmer ».
  final String? label;

  const ConfirmButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,

      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),

        child: isLoading
            ? const SizedBox(
                key: ValueKey('loading'),
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label ?? context.l10n.commonConfirm,
                key: const ValueKey('label'),
              ),
      ),
    );
  }
}
