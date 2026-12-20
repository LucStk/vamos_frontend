import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class EmailField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const EmailField({super.key, required this.controller, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      decoration: InputDecoration(
        labelText: context.l10n.emailLabel,
        prefixIcon: const Icon(Icons.email_outlined),
      ),
      validator: (value) {
        final email = value?.trim() ?? '';
        if (email.isEmpty) {
          return context.l10n.emailRequired;
        }
        if (!email.contains('@')) {
          return context.l10n.emailInvalid;
        }
        return null;
      },
    );
  }
}
