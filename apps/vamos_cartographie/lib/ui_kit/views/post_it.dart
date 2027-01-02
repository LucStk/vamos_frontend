import 'package:material_ui/material_ui.dart';

/// Un post-it : un carré de papier de couleur ([paper]) collé par le haut, dont le coin en
/// bas à droite se décolle et laisse voir son ombre. [child] est posé dessus.
class PostIt extends StatelessWidget {
  const PostIt({super.key, this.paper = yellow, required this.child});

  static const yellow = Color(0xFFFCE97F);
  static const pink = Color(0xFFFBC6D4);

  final Color paper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomPaint(
      painter: _PostItPainter(paper),
      child: ClipPath(
        clipper: const _PostItClipper(),
        // Ce qui se peint de la couleur du fond prend celle du papier.
        child: Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(surface: paper),
          ),
          // Transparent : le papier est peint dessous, l'encre des boutons
          // dessus.
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// De combien le coin en bas à droite se relève, et où le bord commence à
/// remonter vers lui (en part de la largeur).
const _lift = 10.0;
const _liftFrom = 0.55;

Path _outline(Size size) {
  final Size(width: w, height: h) = size;
  return Path()
    ..lineTo(w, 0)
    ..lineTo(w, h - _lift)
    ..quadraticBezierTo(w * 0.85, h, w * _liftFrom, h)
    ..lineTo(0, h)
    ..close();
}

class _PostItClipper extends CustomClipper<Path> {
  const _PostItClipper();

  @override
  Path getClip(Size size) => _outline(size);

  @override
  bool shouldReclip(_PostItClipper old) => false;
}

class _PostItPainter extends CustomPainter {
  _PostItPainter(this.paper) : _shade = _shadeOf(paper);

  final Color paper;

  /// La bande collée, en haut, à peine plus foncée.
  static const _band = 20.0;

  /// La teinte du papier, à l'ombre.
  final Color _shade;

  static Color _shadeOf(Color paper) {
    final hsl = HSLColor.fromColor(paper);
    return hsl.withLightness(hsl.lightness * 0.52).toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outline = _outline(size);

    // L'ombre garde la forme du papier à plat : elle dépasse donc sous le coin
    // relevé, et c'est elle qui le décolle.
    canvas.drawRect(
      rect.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(outline, Paint()..color = paper);

    final band = Rect.fromLTWH(0, 0, size.width, _band);
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _shade.withValues(alpha: 0.28),
            _shade.withValues(alpha: 0.12),
          ],
        ).createShader(band),
    );

    // Le papier se cambre vers son coin relevé : il y prend la lumière, puis
    // l'ombre.
    final corner = Rect.fromCircle(
      center: Offset(size.width, size.height),
      radius: 100,
    );
    canvas
      ..save()
      ..clipPath(outline)
      ..drawRect(
        corner,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _shade.withValues(alpha: 0.35),
              Colors.white.withValues(alpha: 0.35),
              Colors.white.withValues(alpha: 0),
            ],
            stops: const [0.1, 0.5, 1],
          ).createShader(corner),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PostItPainter old) => old.paper != paper;
}
