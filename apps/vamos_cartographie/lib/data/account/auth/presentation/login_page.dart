import 'package:domain_core/domain_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/data/account/auth/providers/auth_controller.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/ui_kit/ui_kit.dart';
import 'widgets/auth_layout.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    ref.listenManual(authControllerProvider, (previous, next) {
      // L'erreur d'abord : avec Riverpod 3, un AsyncError garde la valeur
      // précédente (ici `null`), donc `hasValue` est vrai aussi sur un échec.
      // Tester `hasValue` en premier prenait un mauvais mot de passe pour une
      // connexion réussie, et le message ne s'affichait jamais.
      if (next case AsyncError(:final error)) {
        final message = error is Failure
            ? context.l10n.failure(error)
            : context.l10n.loginGenericError;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        return;
      }

      if (next is AsyncData && previous?.isLoading == true) {
        const ProfileRoute().go(context);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final l10n = context.l10n;

    return AuthLayout(
      formKey: _formKey,
      icon: Icons.lock_outline,
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      children: [
        EmailField(controller: _emailController, enabled: !isLoading),
        const SizedBox(height: 16),
        PasswordField(
          controller: _passwordController,
          enabled: !isLoading,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _signIn(),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: l10n.loginSubmit,
          isLoading: isLoading,
          onPressed: _signIn,
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: isLoading
              ? null
              : () {
                  const RegisterRoute().go(context);
                },
          child: Text(l10n.loginCreateAccount),
        ),
      ],
    );
  }
}
