import 'package:dartz/dartz.dart' show Left, Right;
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vamos_cartographie/core/errors/server_failures.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/auth.dart';
import 'package:vamos_cartographie/data/account/auth/data/auth_repository.dart';
import 'package:vamos_cartographie/data/account/user_profile/data/user_profile_repository.dart';
import 'package:vamos_cartographie/data/account/user_profile/providers/user_session_providers.dart';
import 'package:vamos_cartographie/screens/account/user_profile/account/delete_account_button.dart';

class _Auth extends Mock implements AuthRepository {}

class _Profiles extends Mock implements UserProfileRepository {}

void main() {
  late _Auth auth;
  late _Profiles profiles;

  setUp(() {
    auth = _Auth();
    profiles = _Profiles();
    when(() => auth.signOut()).thenAnswer((_) async => const Right(null));
  });

  Future<void> open(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('carte')),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) => const Scaffold(body: DeleteAccountButton()),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          userProfileRepositoryProvider.overrideWithValue(profiles),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer mon compte'));
    await tester.pumpAndSettle();
  }

  testWidgets('annuler ne supprime rien', (tester) async {
    await open(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => profiles.deleteAccount());
  });

  testWidgets('confirmer supprime, déconnecte et revient à la carte', (
    tester,
  ) async {
    when(
      () => profiles.deleteAccount(),
    ).thenAnswer((_) async => const Right(null));

    await open(tester);
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    verify(() => auth.signOut()).called(1);
    expect(find.text('carte'), findsOneWidget);
  });

  testWidgets('un échec garde la session et le dit', (tester) async {
    when(
      () => profiles.deleteAccount(),
    ).thenAnswer((_) async => Left<Failure, void>(ServerFailure('panne')));

    await open(tester);
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    verifyNever(() => auth.signOut());
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Supprimer mon compte'), findsOneWidget);
  });
}
