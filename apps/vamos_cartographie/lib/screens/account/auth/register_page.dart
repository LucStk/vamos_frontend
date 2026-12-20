import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vamos_cartographie/routing/routes/auth_routes.dart';
import 'package:vamos_cartographie/ui_kit/ui_kit.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/account/auth/presentation.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.listenManual(authControllerProvider, (previous, next) {
      // L'erreur d'abord : avec Riverpod 3, un AsyncError garde la valeur
      // précédente (ici `null`), donc `hasValue` est vrai aussi sur un échec.
      // Tester `hasValue` en premier menait à la page « inscription réussie »
      // même quand l'inscription avait échoué.
      if (next case AsyncError(:final error)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(_errorMessage(error))));
        return;
      }

      if (next is AsyncData && previous?.isLoading == true) {
        RegisterSuccessRoute(_emailController.text.trim()).go(context);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    await ref
        .read(authControllerProvider.notifier)
        .signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return AuthLayout(
      formKey: _formKey,
      icon: Icons.person_add_outlined,
      title: context.l10n.registerTitle,
      subtitle: context.l10n.registerSubtitle,
      children: [
        EmailField(controller: _emailController, enabled: !isLoading),
        const SizedBox(height: 16),
        PasswordField(
          controller: _passwordController,
          enabled: !isLoading,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.passwordRequiredNew;
            }
            if (value.length < 8) {
              return context.l10n.passwordTooShort(8);
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        PasswordField(
          controller: _confirmationController,
          label: context.l10n.passwordConfirmLabel,
          enabled: !isLoading,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _signUp(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return context.l10n.passwordConfirmRequired;
            }
            if (value != _passwordController.text) {
              return context.l10n.passwordMismatch;
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: context.l10n.registerSubmit,
          isLoading: isLoading,
          onPressed: _signUp,
        ),

        const SizedBox(height: 16),
        TextButton(
          onPressed: isLoading
              ? null
              : () {
                  const LoginRoute().go(context);
                },
          child: Text(context.l10n.registerHaveAccount),
        ),
      ],
    );
  }

  String _errorMessage(Object error) {
    final message = error.toString();

    if (message.contains('User already registered')) {
      return context.l10n.errorEmailAlreadyRegistered;
    }
    if (message.contains('Password should be at least')) {
      return context.l10n.errorPasswordTooShort;
    }
    if (message.contains('Unable to validate email')) {
      return context.l10n.emailInvalid;
    }

    return context.l10n.errorRegister;
  }
}
