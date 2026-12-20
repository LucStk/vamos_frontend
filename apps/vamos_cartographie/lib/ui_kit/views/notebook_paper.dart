import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// La spirale du carnet : des anneaux qui sortent du haut de la feuille et
/// replongent chacun dans son trou.
class NotebookSpiralPainter extends CustomPainter {
  const NotebookSpiralPainter();

  /// La bande au-dessus de la feuille, où la spirale sort du papier : le
  /// haut du papier est à cette distance du haut du dessin.
  static const overhang = 12.0;

  /// Écart voulu entre deux anneaux ; il s'ajuste à la largeur.
  static const _pitch = 22.0;
  static const _inset = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    const paperTop = overhang;
    const holeY = paperTop + 7;
    final count = max(2, ((size.width - 2 * _inset) / _pitch).floor() + 1);
    final step = (size.width - 2 * _inset) / (count - 1);

    final hole = Paint()..color = const Color(0xFF3E3A33);
    final wire = Paint()
      ..color = Colors.blueGrey.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final x = _inset + i * step;
      canvas.drawCircle(const Offset(0, holeY).translate(x, 0), 2.6, hole);
      // L'anneau : il part du trou, passe au-dessus du bord et redescend
      // derrière la feuille, dont on ne voit que l'avant.
      final ring = RRect.fromLTRBR(
        x - 3.5,
        1.5,
        x + 3.5,
        holeY,
        const Radius.circular(3.5),
      );
      canvas.drawRRect(ring, wire);
      canvas.drawLine(Offset(x - 1.6, 3.5), Offset(x - 1.6, holeY - 3), shine);
    }
  }

  @override
  bool shouldRepaint(NotebookSpiralPainter old) => false;
}

/// Une feuille de carnet, peinte plutôt que chargée : un papier jauni, des
/// plis à peine marqués, et le grain des fibres du papier. Le hasard est
/// figé (graine fixe) : la feuille est la même à chaque ouverture.
class NotebookPaperPainter extends CustomPainter {
  static const paper = Color(0xFFF2E4BD);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(7);
    final w = size.width;
    final h = size.height;

    // Les plis : de larges taches de lumière et d'ombre, très douces.
    for (var i = 0; i < 7; i++) {
      final center = Offset(random.nextDouble() * w, random.nextDouble() * h);
      final radius = (0.25 + random.nextDouble() * 0.35) * max(w, h);
      final light = i.isEven;
      final tint = light ? Colors.white : const Color(0xFF8C7B5E);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            // La même teinte jusqu'au bord, de plus en plus transparente :
            // vers `Colors.transparent` (un noir), le dégradé grisaillerait.
            colors: [
              tint.withValues(alpha: light ? 0.25 : 0.12),
              tint.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    // Les arêtes des plis : de longues lignes brisées, claire et sombre
    // côte à côte, comme une feuille qu'on a dépliée.
    for (var i = 0; i < 5; i++) {
      var point = Offset(random.nextDouble() * w, random.nextDouble() * h);
      final angle = random.nextDouble() * pi;
      final path = Path()..moveTo(point.dx, point.dy);
      for (var k = 0; k < 4; k++) {
        final a = angle + (random.nextDouble() - 0.5) * 0.6;
        final length = 60 + random.nextDouble() * 120;
        point += Offset(cos(a), sin(a)) * length;
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFF8C7B5E).withValues(alpha: 0.08),
      );
      canvas.drawPath(
        path.shift(const Offset(1.2, 1.2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withValues(alpha: 0.35),
      );
    }

    // Les fibres : de petits traits clairs et sombres, dans tous les sens.
    final fibres = (w * h / 450).round();
    final dark = Paint()
      ..color = const Color(0xFF7A6A50).withValues(alpha: 0.07)
      ..strokeWidth = 0.7;
    final light = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 0.7;
    for (var i = 0; i < fibres; i++) {
      final start = Offset(random.nextDouble() * w, random.nextDouble() * h);
      final a = random.nextDouble() * pi;
      final length = 2 + random.nextDouble() * 6;
      canvas.drawLine(
        start,
        start + Offset(cos(a), sin(a)) * length,
        i.isEven ? dark : light,
      );
    }
  }

  @override
  bool shouldRepaint(NotebookPaperPainter old) => false;
}
