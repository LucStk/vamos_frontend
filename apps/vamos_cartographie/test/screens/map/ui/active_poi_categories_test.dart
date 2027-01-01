import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/point_of_interest.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/controls/active_poi_categories.dart';

class _Layer extends PoiLayer {
  _Layer(this.initial);

  final PoiLayerState initial;

  @override
  PoiLayerState build() => initial;
}

class _Categories extends PoiCategories {
  _Categories(this.initial);

  final Set<PoiCategory> initial;

  @override
  Set<PoiCategory> build() => initial;
}

void main() {
  Future<void> show(
    WidgetTester tester,
    Set<PoiCategory> categories, {
    PoiLayerState layer = const PoiLayerState(),
  }) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          poiLayerProvider.overrideWith(() => _Layer(layer)),
          poiCategoriesProvider.overrideWith(() => _Categories(categories)),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: const Align(
              alignment: Alignment.topLeft,
              child: ActivePoiCategories(),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('une seule ligne, qui défile quand elle dépasse', (tester) async {
    await show(tester, PoiCategory.values.toSet());

    final rows = tester
        .widgetList(find.byType(InputChip))
        .map((chip) => tester.getCenter(find.byWidget(chip)).dy)
        .toSet();
    expect(rows, hasLength(1));

    final last = find.text('Gares');
    expect(tester.getTopLeft(last).dx, greaterThan(390));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-3000, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopRight(last).dx, lessThan(390));
  });

  testWidgets('le « i » reste à droite de l\'écran', (tester) async {
    final info = find.byIcon(Icons.info_outline);
    await show(tester, {PoiCategory.eau});
    final alone = tester.getCenter(info).dx;
    expect(alone, greaterThan(340));

    await tester.pumpWidget(const SizedBox());
    await show(tester, PoiCategory.values.toSet());
    expect(tester.getCenter(info).dx, alone);
  });

  testWidgets('le « i » ouvre le crédit, qui se referme', (tester) async {
    await show(tester, {PoiCategory.eau});
    expect(find.textContaining('OpenStreetMap'), findsNothing);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);

    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('le message vient sous la ligne', (tester) async {
    await show(tester, {
      PoiCategory.camping,
      PoiCategory.eau,
    }, layer: const PoiLayerState(someHidden: true));
    final chip = tester.getRect(find.byType(InputChip).first);
    final message = tester.getRect(find.textContaining('Zoomez'));
    expect(message.top, greaterThanOrEqualTo(chip.bottom));
  });
}
