import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Propose de se connecter ou de créer un compte, pour une action qui en
/// demande un.
///
/// Préférable à un bouton absent : le visiteur voit ce qu'il peut faire, et
/// apprend ici ce qui lui manque, au lieu de tomber sur un bouton mort.
///
/// [message] dit ce qui demande un compte : « Connectez-vous ou créez un
/// compte pour mettre un voyage en favori. »
Future<void> showSignInRequiredDialog(
  BuildContext context, {
  required String message,
}) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: Text(context.l10n.signInRequiredTitle),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: Text(context.l10n.commonLater),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(dialogContext).pop();
          const RegisterRoute().push(context);
        },
        child: Text(context.l10n.loginCreateAccount),
      ),
      FilledButton(
        onPressed: () {
          Navigator.of(dialogContext).pop();
          const LoginRoute().push(context);
        },
        child: Text(context.l10n.loginSubmit),
      ),
    ],
  ),
);
