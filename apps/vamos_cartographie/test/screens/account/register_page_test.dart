import 'package:dartz/dartz.dart' show Left;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthApiException;
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/auth/data/sign_in_exceptions_mappers.dart';
import 'package:vamos_cartographie/data/account/auth/data/sign_in_failures.dart';
import 'package:vamos_cartographie/screens/account/auth/register_page.dart';

class _Auth extends Mock implements AuthRepository {}

void main() {
  Future<void> register(WidgetTester tester, SignInFailure failure) async {
    final auth = _Auth();
    when(
      () => auth.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Left(failure));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RegisterPage(),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'a@exemple.fr');
    await tester.enterText(fields.at(1), 'motdepasse');
    await tester.enterText(fields.at(2), 'motdepasse');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('une adresse déjà inscrite est annoncée', (tester) async {
    await register(
      tester,
      signInExceptionsMapper(
        const AuthApiException(
          'User already registered',
          statusCode: '422',
          code: 'user_already_exists',
        ),
      ),
    );

    expect(
      find.text('Un compte existe déjà avec cette adresse e-mail.'),
      findsOneWidget,
    );
  });

  testWidgets('une cause inconnue montre le message de Supabase', (
    tester,
  ) async {
    await register(
      tester,
      AuthUnknownFailure(message: 'Error sending confirmation email'),
    );

    expect(
      find.textContaining('Error sending confirmation email'),
      findsOneWidget,
    );
  });
}
