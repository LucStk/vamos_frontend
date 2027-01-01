import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_cartographie/core/l10n/app_locale_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/recent_trips_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/account_panel.dart';

void main() {
  testWidgets('la langue : ses initiales, et les noms complets dans le menu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_locale': 'fr'});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          recentTripsProvider.overrideWithValue(const []),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: ref.watch(appLocaleProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AccountPanel(onClosed: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('FR'), findsOneWidget);
    expect(find.text('Langue'), findsNothing);

    await tester.tap(find.text('FR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('EN'), findsOneWidget);
  });
}
