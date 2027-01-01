import 'package:material_ui/material_ui.dart';

/// Le titre « On the road / Again » du visuel Play Store, avec son ombre
/// longue blanche. [progress] (0 → 1) déroule l'animation : chaque ligne entre
/// par un côté, puis son ombre s'étire vers le haut à gauche.
class IntroTitle extends StatelessWidget {
  const IntroTitle({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'On the road Again',
      image: true,
      child: FittedBox(
        child: CustomPaint(
          size: const Size(456, 240),
          painter: _IntroTitlePainter(progress),
        ),
      ),
    );
  }
}

/// Les mesures sont celles du visuel d'origine (1024 × 500), en pixels.
class _IntroTitlePainter extends CustomPainter {
  _IntroTitlePainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const _shadowLength = 58.0;

  /// L'ombre déborde aussi un peu en bas à droite, comme un liseré.
  static const _shadowRim = 4.5;

  static const _roadStyle = TextStyle(
    fontFamily: 'Staatliches',
    fontSize: 72,
    letterSpacing: -1.3,
    fontWeight: FontWeight.w700,
  );
  static const _againStyle = TextStyle(
    fontFamily: 'Montserrat',
    fontSize: 110,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
  );

  final _road = _Line('ON THE ROAD', _roadStyle, const Offset(70, 112));
  final _again = _Line('Again', _againStyle, const Offset(88, 212));

  @override
  void paint(Canvas canvas, Size size) {
    final roadShift = Offset(-600 * (1 - _step(0, .4)), 0);
    final againShift = Offset(600 * (1 - _step(.25, .65)), 0);

    // Les deux ombres d'abord : celle d'« Again » passe sous « On the road ».
    _paintShadow(canvas, _road, roadShift, _step(.4, .8));
    _paintShadow(canvas, _again, againShift, _step(.6, 1));
    _road.paintInk(canvas, roadShift);
    _again.paintInk(canvas, againShift);
  }

  double _step(double begin, double end) => Interval(
    begin,
    end,
    curve: Curves.easeOutCubic,
  ).transform(progress.value);

  void _paintShadow(Canvas canvas, _Line line, Offset shift, double growth) {
    if (growth == 0) return;
    for (var d = -_shadowRim; d <= _shadowLength; d += .5) {
      line.paintWhite(canvas, shift - Offset(d, d) * growth);
    }
  }

  @override
  bool shouldRepaint(_IntroTitlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Une ligne du titre, mise en page une fois par couleur. [baseline] est le
/// point de départ de sa ligne de base.
class _Line {
  _Line(String text, TextStyle style, this.baseline)
    : _ink = _layout(text, style.copyWith(color: const Color(0xFF1C2E3D))),
      _white = _layout(text, style.copyWith(color: Colors.white));

  final Offset baseline;
  final TextPainter _ink;
  final TextPainter _white;

  static TextPainter _layout(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  void paintInk(Canvas canvas, Offset shift) => _paint(canvas, _ink, shift);

  void paintWhite(Canvas canvas, Offset shift) => _paint(canvas, _white, shift);

  void _paint(Canvas canvas, TextPainter painter, Offset shift) {
    final ascent = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.paint(canvas, baseline + shift - Offset(0, ascent));
  }
}
