import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/routing/presentation/map_switch_bar.dart';

void main() {
  testWidgets('le marque-page de la vue courante dépasse, et se lève '
      'quand on y vient', (tester) async {
    final router = GoRouter(
      routes: [
        // Comme dans l'app : la barre de l'Explorer reste montée dessous.
        ShellRoute(
          builder: (_, state, child) => Stack(
            fit: StackFit.expand,
            children: [
              const Scaffold(
                bottomNavigationBar: MapSwitchBar(current: MapView.explore),
              ),
              IgnorePointer(ignoring: state.uri.path == '/', child: child),
            ],
          ),
          routes: [
            StatefulShellRoute.indexedStack(
              pageBuilder: (_, state, shell) =>
                  NoTransitionPage(key: state.pageKey, child: shell),
              branches: [
                for (final view in MapView.values)
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: view.path,
                        pageBuilder: (_, state) => NoTransitionPage(
                          key: state.pageKey,
                          child: view == MapView.explore
                              ? const SizedBox.shrink()
                              : Scaffold(
                                  bottomNavigationBar: MapSwitchBar(
                                    current: view,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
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
    double top(String name) => tester.getTopLeft(find.byTooltip(name).last).dy;

    expect(find.text('Explorer'), findsNothing);
    expect(top('Explorer'), lessThan(top('Atlas')));
    expect(top('Découverte'), top('Atlas'));

    final low = top('Découverte');
    final high = top('Explorer');

    /// [name] s'appuie, se lève peu à peu, et finit seul en haut.
    Future<void> rises(String name, {required String from}) async {
      await tester.tap(find.byTooltip(name).last);
      await tester.pump();
      expect(top(name), low);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(top(name), allOf(lessThan(low), greaterThan(high)));
      await tester.pumpAndSettle();
      expect(top(name), high);
      expect(top(from), low);
    }

    await rises('Découverte', from: 'Explorer');
    await rises('Atlas', from: 'Découverte');
    await rises('Explorer', from: 'Atlas');
    await rises('Atlas', from: 'Explorer');
    await rises('Découverte', from: 'Atlas');
  });
}
