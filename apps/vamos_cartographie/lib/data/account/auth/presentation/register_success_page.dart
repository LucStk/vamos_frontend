import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/ui_kit/ui_kit.dart';

// Imports des widgets partagés
import 'widgets/auth_layout.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      icon: Icons.mark_email_read_outlined,
      title: context.l10n.registerSuccessTitle,
      subtitle: context.l10n.registerSuccessSubtitle,
      children: [
        Text(
          context.l10n.registerSuccessSentTo,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          email,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.registerSuccessInstructions,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 32),
        PrimaryButton(
          label: context.l10n.registerBackToLogin,
          onPressed: () {
            const LoginRoute().go(context);
          },
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            // TODO: Ajouter le renvoi de l'e-mail de confirmation.
          },
          child: Text(context.l10n.registerResendEmail),
        ),
      ],
    );
  }
}
