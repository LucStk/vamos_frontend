import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_block.dart';
import 'package:vamos_cartographie/data/trip/content/domain/content_container.dart';
import 'package:vamos_cartographie/data/trip/content/injection/content_providers.dart';
import 'package:vamos_cartographie/screens/shared/content/content_carousel_picker.dart';
import 'package:vamos_cartographie/core/l10n/app_localizations.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_notebook.dart';

const _blocks = <ContentBlock>[
  NoteBlock(id: Id('n1'), order: 0, title: 'Lisbonne', text: 'Arrivée.'),
  ImageBlock(id: Id('i1'), order: 1, url: 'http://x/a.jpg', filename: 'a'),
  NoteBlock(id: Id('n2'), order: 2, text: 'Fado le soir.'),
];

Widget _app({
  required bool editable,
  List<ContentBlock> blocks = _blocks,
}) => ProviderScope(
  overrides: [contentBlocksProvider.overrideWith((ref, _) async => blocks)],
  child: MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: TripNotebookSheet(tripId: const Id('t'), editable: editable),
    ),
  ),
);

void main() {
  final header = find.byKey(const ValueKey('notebook_header'));

  /// Ce que le carnet montre de l'écran de test, haut de 600 px.
  double shown(WidgetTester tester) => 600 - tester.getTopLeft(header).dy;

  testWidgets('sans contenu, le carnet replié ne montre que sa tête', (
    tester,
  ) async {
    for (final editable in [false, true]) {
      await tester.pumpWidget(_app(editable: editable, blocks: const []));
      await tester.pumpAndSettle();
      expect(shown(tester), moreOrLessEquals(36, epsilon: 1));
      expect(find.byIcon(Icons.add).hitTestable(), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('un contenu court se lit en entier sur le carnet replié', (
    tester,
  ) async {
    await tester.pumpWidget(_app(editable: false, blocks: [_blocks.first]));
    await tester.pumpAndSettle();
    expect(find.text('Lisbonne').hitTestable(), findsOneWidget);
    expect(find.text('Arrivée.').hitTestable(), findsOneWidget);
  });

  testWidgets('un contenu long montre son début, et le reste au toucher', (
    tester,
  ) async {
    await tester.pumpWidget(_app(editable: false));
    await tester.pumpAndSettle();
    expect(find.text('Lisbonne').hitTestable(), findsOneWidget);
    // La tête, et un cinquième de l'écran.
    expect(shown(tester), moreOrLessEquals(36 + 120, epsilon: 1));

    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(shown(tester), greaterThan(400));

    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(shown(tester), moreOrLessEquals(36 + 120, epsilon: 1));
  });

  testWidgets('le lecteur lit les contenus à la suite, sans barre « + »', (
    tester,
  ) async {
    await tester.pumpWidget(_app(editable: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notebook_header')));
    await tester.pumpAndSettle();
    expect(find.text('Lisbonne'), findsOneWidget);
    expect(find.text('Arrivée.'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
  });

  testWidgets(
    'l’éditeur a une barre « + » avant, entre et après les contenus',
    (tester) async {
      // Assez haut pour que toute la page soit construite.
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(editable: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('notebook_header')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.add), findsNWidgets(_blocks.length + 1));
      expect(find.byIcon(Icons.drag_indicator), findsNWidgets(_blocks.length));
    },
  );

  testWidgets('dans une fiche qui défile, le carnet se compose aussi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          contentBlocksProvider.overrideWith((ref, _) async => _blocks),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  CustomScrollView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    slivers: [
                      ContentNotebook(
                        container: tripContainer(const Id('t')),
                        editable: true,
                        emptyHint: '',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add), findsNWidgets(_blocks.length + 1));

    // La dernière note, saisie par sa poignée, remonte en tête.
    final handle = find.byIcon(Icons.drag_indicator).last;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Fado le soir.')).dy,
      lessThan(tester.getTopLeft(find.text('Lisbonne')).dy),
    );
  });

  testWidgets('tiré, le carnet reste à la hauteur où on le lâche', (
    tester,
  ) async {
    await tester.pumpWidget(_app(editable: false));
    await tester.pumpAndSettle();
    final header = find.byKey(const ValueKey('notebook_header'));
    final closedTop = tester.getTopLeft(header).dy;

    await tester.timedDrag(
      header,
      const Offset(0, -150),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(header).dy,
      moreOrLessEquals(closedTop - 150, epsilon: 4),
    );
  });
}
