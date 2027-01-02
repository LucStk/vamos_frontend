import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/ui_kit/views/anchored_popup.dart';

void main() {
  const popup = Key('popup');

  /// Le rectangle d'un pop-up de [size] ancré en [anchor], sur un téléphone de
  /// 360 × 640 dont l'encoche prend 30 en haut.
  Future<Rect> place(
    WidgetTester tester,
    Rect anchor, {
    Size size = const Size(200, 100),
    bool below = false,
    double alignment = 0,
  }) async {
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 60);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AnchoredPopup(
          anchor: anchor,
          below: below,
          alignment: alignment,
          child: SizedBox.fromSize(key: popup, size: size),
        ),
      ),
    );
    return tester.getRect(find.byKey(popup));
  }

  Rect at(double x, double y) => Rect.fromLTWH(x, y, 0, 0);

  testWidgets('au milieu : centré, au-dessus de l\'ancre', (tester) async {
    expect(
      await place(tester, at(180, 300)),
      const Rect.fromLTWH(80, 192, 200, 100),
    );
  });

  testWidgets('près d\'un bord : décalé, sans dépasser', (tester) async {
    expect((await place(tester, at(5, 300))).left, 8);
    expect((await place(tester, at(355, 300))).right, 352);
  });

  testWidgets('sans place au-dessus : dessous, et inversement', (tester) async {
    expect((await place(tester, at(180, 100))).top, 108);
    expect((await place(tester, at(180, 600), below: true)).bottom, 592);
  });

  testWidgets('une ancre hors de l\'écran : le pop-up y reste', (tester) async {
    expect((await place(tester, at(-500, -500))).topLeft, const Offset(8, 38));
    expect(
      (await place(tester, at(900, 900))).bottomRight,
      const Offset(352, 632),
    );
  });

  testWidgets('plus grand que l\'écran : réduit à l\'écran', (tester) async {
    expect(
      await place(tester, at(180, 300), size: const Size(900, 900)),
      const Rect.fromLTRB(8, 38, 352, 632),
    );
  });

  testWidgets('aligné sur un bord de l\'ancre', (tester) async {
    const button = Rect.fromLTWH(100, 300, 60, 60);
    expect((await place(tester, button, alignment: -1)).left, 100);
    const right = Rect.fromLTWH(280, 300, 60, 60);
    expect((await place(tester, right, alignment: 1)).right, 340);
  });
}
