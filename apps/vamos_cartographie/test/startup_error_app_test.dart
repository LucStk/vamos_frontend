import 'package:flutter_test/flutter_test.dart';
import 'package:vamos_cartographie/bootstrap.dart';
import 'package:vamos_cartographie/startup_error_app.dart';

void main() {
  // Les tests tournent sans --dart-define-from-file : la configuration manque.
  testWidgets('sans configuration, le démarrage affiche l’erreur', (
    tester,
  ) async {
    runVamos();
    await tester.pumpAndSettle();

    expect(find.byType(StartupErrorApp), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
  });
}
