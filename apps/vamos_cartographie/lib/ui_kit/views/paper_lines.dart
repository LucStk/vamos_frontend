import 'package:material_ui/material_ui.dart';

/// Le papier d'un carnet, posé derrière [child] : ses lignes tous les
/// [lineHeight] pixels, et sa marge verticale à [margin] du bord gauche.
/// Chacune est facultative — la page d'un carnet a une marge sur toute sa
/// hauteur, le seul bloc de texte n'a que des lignes.
///
/// Pour que le texte repose sur les lignes, donner à [lineHeight] la hauteur
/// de ligne du style dans lequel il est écrit.
class PaperLines extends StatelessWidget {
  const PaperLines({
    super.key,
    required this.child,
    this.lineHeight,
    this.margin,
  });

  final Widget child;

  /// Écart entre deux lignes ; null : pas de lignes.
  final double? lineHeight;

  /// Distance de la marge au bord gauche ; null : pas de marge.
  final double? margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PaperPainter(
        lineHeight: lineHeight,
        margin: margin,
        lineColor: scheme.outlineVariant,
        // La marge se voit un peu plus que les lignes, comme à l'encre rouge
        // d'un cahier — ici dans la couleur de l'app.
        marginColor: scheme.primary.withValues(alpha: 0.4),
      ),
      child: child,
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({
    required this.lineHeight,
    required this.margin,
    required this.lineColor,
    required this.marginColor,
  });

  final double? lineHeight;
  final double? margin;
  final Color lineColor;
  final Color marginColor;

  @override
  void paint(Canvas canvas, Size size) {
    final height = lineHeight;
    if (height != null && height > 0) {
      final paint = Paint()
        ..color = lineColor
        ..strokeWidth = 1;
      // Sous chaque ligne de texte, et non au-dessus de la première.
      for (var y = height; y <= size.height; y += height) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
    final x = margin;
    if (x != null && x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = marginColor
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.lineHeight != lineHeight ||
      old.margin != margin ||
      old.lineColor != lineColor ||
      old.marginColor != marginColor;
}
