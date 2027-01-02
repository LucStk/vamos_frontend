import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/dialog/info_dialog.dart';

const _screen = Size(400, 800);

Widget _app({
  required bool? hasContent,
  double content = 100,
  Object? contentKey,
  Widget? footer,
  ValueChanged<double>? onSettle,
}) => MaterialApp(
  home: Scaffold(
    body: InfoDialog(
      header: const SizedBox(height: 40, child: Text('Titre')),
      hasContent: hasContent,
      contentKey: contentKey,
      footer: footer,
      onSettle: onSettle,
      onClose: () {},
      sections: [
        SizedBox(key: const ValueKey('content'), height: content),
      ],
    ),
  ),
);

/// La hauteur visible de la fiche, depuis le bas de l'écran.
double _height(WidgetTester tester) =>
    _screen.height -
    kInfoDialogMargin -
    tester
        .getTopLeft(
          find
              .descendant(
                of: find.byType(InfoDialog),
                matching: find.byType(Material),
              )
              .first,
        )
        .dy;

/// Barre (20), nom (40) et marge (20).
const _header = 80.0;
const _limit = (800 - 2 * kInfoDialogMargin) * kPartialDialogHeightFactor;

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('sans contenu, la fiche se réduit à son en-tête', (tester) async {
    phone(tester);
    final settled = <double>[];
    await tester.pumpWidget(_app(hasContent: false, onSettle: settled.add));
    await tester.pumpAndSettle();
    expect(_height(tester), moreOrLessEquals(_header, epsilon: 1));
    expect(
      settled.last,
      moreOrLessEquals(_header + kInfoDialogMargin, epsilon: 1),
    );
  });

  testWidgets('un contenu court se voit en entier, un long est coupé', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(hasContent: true));
    await tester.pumpAndSettle();
    // Le trait sous l'en-tête, et 16 px autour du contenu.
    expect(
      _height(tester),
      moreOrLessEquals(_header + 1 + 32 + 100, epsilon: 1),
    );

    await tester.pumpWidget(_app(hasContent: true, content: 2000));
    await tester.pumpAndSettle();
    expect(_height(tester), moreOrLessEquals(_limit, epsilon: 1));
  });

  testWidgets('le contenu qui arrive déplie la fiche, sans refaire attendre '
      'la caméra', (tester) async {
    phone(tester);
    final settled = <double>[];
    await tester.pumpWidget(
      _app(hasContent: null, content: 0, onSettle: settled.add),
    );
    await tester.pumpAndSettle();
    expect(_height(tester), moreOrLessEquals(_header, epsilon: 1));
    expect(
      settled.single,
      moreOrLessEquals(_limit + kInfoDialogMargin, epsilon: 1),
    );

    await tester.pumpWidget(_app(hasContent: true, onSettle: settled.add));
    await tester.pumpAndSettle();
    expect(
      settled.last,
      moreOrLessEquals(_header + 133 + kInfoDialogMargin, epsilon: 1),
    );
  });

  testWidgets('la taille réglée à la main est gardée d’une fiche à l’autre', (
    tester,
  ) async {
    phone(tester);
    await tester.pumpWidget(_app(hasContent: true, contentKey: 1));
    await tester.pumpAndSettle();
    // Une voisine vide : elle se réduit d'elle-même.
    await tester.pumpWidget(_app(hasContent: false, contentKey: 2));
    await tester.pumpAndSettle();
    expect(_height(tester), moreOrLessEquals(_header, epsilon: 1));

    // Ouverte à la main, la suivante le reste.
    await tester.tapAt(tester.getTopLeft(find.text('Titre')).translate(150, -8));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(hasContent: false, contentKey: 3));
    await tester.pumpAndSettle();
    expect(_height(tester), moreOrLessEquals(_header + 133, epsilon: 1));
  });

  testWidgets('un pied à valider se voit même sans contenu', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      _app(hasContent: false, content: 0, footer: const Text('Confirmer')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Confirmer').hitTestable(), findsOneWidget);
  });
}
