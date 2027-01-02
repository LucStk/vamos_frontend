import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/map_style_button.dart';

void main() {
  testWidgets('les familles du réseau choisi, une seule à la fois', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [networkTilesProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 0, 92),
                child: MapStyleButton(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MapStyleButton));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNothing);

    await tester.tap(find.text('Pistes cyclables'));
    await tester.pumpAndSettle();
    expect(find.text('GR'), findsNothing);
    await tester.tap(find.text('La Vélodyssée'));
    await tester.pumpAndSettle();
    expect(
      container.read(highlightedFamilyProvider),
      ItineraryFamily.velodyssee,
    );

    // Un autre réseau : ses familles, et toutes montrées.
    await tester.tap(find.text('GR et sentiers'));
    await tester.pumpAndSettle();
    expect(find.text('La Vélodyssée'), findsNothing);
    expect(find.text('GR'), findsOneWidget);
    expect(container.read(highlightedFamilyProvider), isNull);

    // Un réseau sans familles.
    await tester.tap(find.text('Voies ferrées'));
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('le panneau reste dans l\'écran, même couché', (tester) async {
    SharedPreferences.setMockInitialValues({});
    const screen = Size(640, 260);
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [networkTilesProvider.overrideWith((ref) async => null)],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomRight,
              child: MapStyleButton(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MapStyleButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final panel = tester.getRect(find.byType(SingleChildScrollView));
    expect((Offset.zero & screen).expandToInclude(panel), Offset.zero & screen);
  });
}
