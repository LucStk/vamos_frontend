import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class DisplayNameField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;

  const DisplayNameField({
    super.key,
    required this.controller,
    this.enabled = true,
    this.onFieldSubmitted,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onChanged: onChanged,
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.nickname],
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: context.l10n.displayNameLabel,
        hintText: context.l10n.displayNameHint,
        prefixIcon: const Icon(Icons.person_outline),
      ),
      validator: (value) {
        final name = value?.trim() ?? '';
        if (name.isEmpty) {
          return context.l10n.displayNameRequired;
        }
        if (name.length < 2) {
          return context.l10n.displayNameTooShort(2);
        }
        if (name.length > 50) {
          return context.l10n.displayNameTooLong(50);
        }
        return null;
      },
    );
  }
}
