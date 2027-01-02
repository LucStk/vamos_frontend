import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/app_localizations.dart';
import 'package:vamos_cartographie/core/network/backend_health.dart';
import 'package:vamos_cartographie/core/services/connectivity/presentation/backend_health_banner.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';

void main() {
  late bool reachable;
  late int probes;
  late BackendHealthMonitor monitor;

  setUp(() {
    reachable = false;
    probes = 0;
    monitor = BackendHealthMonitor(
      probe: () async {
        probes++;
        return reachable;
      },
    );
  });
  tearDown(() => monitor.dispose());

  test('une requête perdue ne suffit pas à se dire hors connexion', () async {
    reachable = true;
    await monitor.reportUnreachable();
    expect(monitor.value, BackendHealth.online);
    expect(monitor.reconnections.value, 0);
  });

  test('une réponse reçue pendant la vérification l\'emporte', () async {
    final probe = Completer<bool>();
    final monitor = BackendHealthMonitor(probe: () => probe.future);
    addTearDown(monitor.dispose);
    final verified = monitor.reportUnreachable();
    monitor.reportReachable();
    probe.complete(false);
    await verified;
    expect(monitor.value, BackendHealth.online);
  });

  testWidgets('hors connexion, revient en ligne sans qu\'on y touche', (
    tester,
  ) async {
    await monitor.reportUnreachable();
    expect(monitor.value, BackendHealth.offline);

    await tester.pump(const Duration(seconds: 2));
    expect(monitor.value, BackendHealth.offline);
    expect(probes, 2);

    reachable = true;
    await tester.pump(const Duration(seconds: 4));
    expect(monitor.value, BackendHealth.online);
    expect(monitor.reconnections.value, 1);
  });

  testWidgets('pas d\'essai en arrière-plan, un aussitôt au retour', (
    tester,
  ) async {
    await monitor.reportUnreachable();
    monitor.pause();
    await tester.pump(const Duration(minutes: 5));
    expect(probes, 1);

    reachable = true;
    monitor.resume();
    await tester.pump();
    expect(monitor.value, BackendHealth.online);
  });

  testWidgets('le badge dit ce que l\'appui a donné', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BackendHealthBanner(
          monitor: monitor,
          child: const SizedBox.expand(),
        ),
      ),
    );
    await monitor.reportUnreachable();
    await tester.pump();

    await tester.tap(find.text('Hors connexion'));
    await tester.pump();
    expect(find.text('Reconnexion…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    reachable = true;
    await tester.tap(find.text('Toujours hors connexion'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Reconnecté'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Reconnecté'), findsNothing);
  });
}
