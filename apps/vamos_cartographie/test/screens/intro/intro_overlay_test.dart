import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/screens/intro/intro_overlay.dart';
import 'package:vamos_cartographie/screens/intro/intro_title.dart';

void main() {
  const app = Key('app');

  Future<void> pumpIntro(WidgetTester tester, {bool still = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: const IntroOverlay(child: SizedBox(key: app)),
        ),
        home: const SizedBox(),
      ),
    );
    // Le décodage de l'image est réel : il sort de l'horloge simulée.
    final context = tester.element(find.byType(IntroOverlay));
    await tester.runAsync(
      () => Future.wait([
        for (final layer in ['landscape', 'silhouette'])
          precacheImage(AssetImage('assets/intro/$layer.webp'), context),
      ]),
    );
    await tester.pump();
  }

  testWidgets('le titre s’anime, puis l’app prend sa place', (tester) async {
    await pumpIntro(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(IntroTitle), findsOneWidget);
    expect(find.byKey(app), findsNothing);

    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.byType(IntroTitle), findsOneWidget);
    expect(find.byKey(app), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(IntroTitle), findsNothing);
    expect(find.byKey(app), findsOneWidget);
  });

  testWidgets('un toucher abrège l’écran d’accueil', (tester) async {
    await pumpIntro(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(IntroOverlay));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();

    expect(find.byType(IntroTitle), findsNothing);
    expect(find.byKey(app), findsOneWidget);
  });

  testWidgets('sans animations, tout est posé d’emblée', (tester) async {
    await pumpIntro(tester, still: true);
    final title = tester.widget<IntroTitle>(find.byType(IntroTitle));
    expect(title.progress.value, 1);
    final slide = tester.widget<SlideTransition>(
      find.descendant(
        of: find.byType(IntroOverlay),
        matching: find.byType(SlideTransition),
      ),
    );
    expect(slide.position.value, Offset.zero);
  });
}
