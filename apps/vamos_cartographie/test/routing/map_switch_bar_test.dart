import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

void main() {
  testWidgets('le marque-page de la vue courante dépasse, et un appui change '
      'de vue', (tester) async {
    final router = GoRouter(
      routes: [
        for (final view in MapView.values)
          GoRoute(
            path: view.path,
            builder: (_, _) =>
                Scaffold(bottomNavigationBar: MapSwitchBar(current: view)),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    double top(String name) => tester.getTopLeft(find.byTooltip(name)).dy;

    expect(find.text('Explorer'), findsNothing);
    expect(top('Explorer'), lessThan(top('Atlas')));
    expect(top('Découverte'), top('Atlas'));

    await tester.tap(find.byTooltip('Découverte'));
    await tester.pumpAndSettle();
    expect(top('Découverte'), lessThan(top('Explorer')));
  });
}
