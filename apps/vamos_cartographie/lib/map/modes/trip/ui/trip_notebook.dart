import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le carnet du voyage, en bas à gauche de l'écran : un petit carnet à
/// spirale. Le toucher ouvre le contenu du voyage — à lire pour un lecteur, à
/// composer pour son auteur : c'est l'écran qui choisit ([onTap]).
class TripNotebookButton extends StatelessWidget {
  const TripNotebookButton({
    super.key,
    required this.tooltip,
    required this.onTap,
  });

  static const size = Size(46, 60);

  /// Marge autour du carnet et des boutons du bas de l'écran.
  static const margin = 12.0;

  /// Hauteur à laisser libre au-dessus du bas de l'écran : le carnet et sa
  /// marge.
  static const clearance = 60.0 + 2 * margin;

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          size: size,
          painter: _NotebookPainter(
            cover: Colors.amber.shade400,
            label: scheme.surface,
            ink: scheme.outlineVariant,
            page: Colors.white,
            ring: Colors.blueGrey.shade700,
          ),
        ),
      ),
    );
  }
}

/// Un carnet vu de face, à la française (plus haut que large), sa spirale
/// en haut.
class _NotebookPainter extends CustomPainter {
  _NotebookPainter({
    required this.cover,
    required this.label,
    required this.ink,
    required this.page,
    required this.ring,
  });

  final Color cover;
  final Color label;
  final Color ink;
  final Color page;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const top = 6.0;

    // Les pages dépassent un peu de la couverture, à droite et en bas.
    final pages = RRect.fromLTRBR(3, top + 2, w, h, const Radius.circular(4));
    final coverRect = RRect.fromLTRBR(
      0,
      top,
      w - 3,
      h - 2,
      const Radius.circular(4),
    );
    canvas.drawShadow(Path()..addRRect(pages), Colors.black, 3, false);
    canvas.drawRRect(pages, Paint()..color = page);
    canvas.drawRRect(
      pages,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawRRect(coverRect, Paint()..color = cover);

    // L'étiquette, et ses deux lignes à écrire.
    final labelRect = RRect.fromLTRBR(
      w * 0.18,
      h * 0.38,
      w * 0.76,
      h * 0.62,
      const Radius.circular(2),
    );
    canvas.drawRRect(labelRect, Paint()..color = label);
    final line = Paint()
      ..color = ink
      ..strokeWidth = 1;
    for (final y in [h * 0.46, h * 0.54]) {
      canvas.drawLine(Offset(w * 0.25, y), Offset(w * 0.69, y), line);
    }

    // La spirale : un trou dans la couverture, et l'anneau qui passe
    // par-dessus le bord.
    const rings = 5;
    final step = (w - 3 - 12) / (rings - 1);
    final hole = Paint()..color = Colors.black.withValues(alpha: 0.45);
    final wire = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < rings; i++) {
      final x = 6 + i * step;
      canvas.drawCircle(Offset(x, top + 5), 1.4, hole);
      canvas.drawRRect(
        RRect.fromLTRBR(x - 2, 0.8, x + 2, top + 5, const Radius.circular(2)),
        wire,
      );
    }
  }

  @override
  bool shouldRepaint(_NotebookPainter old) =>
      old.cover != cover ||
      old.label != label ||
      old.ink != ink ||
      old.page != page ||
      old.ring != ring;
}

/// Le carnet de l'auteur : composer le contenu du voyage — ajouter, retirer,
/// modifier et réordonner ses notes et ses photos, en grille — avec, en bas
/// au centre, de quoi le voir rendu comme le verront ses lecteurs.
///
/// Un dialog qui couvre presque tout l'écran, sur une feuille de papier
/// blanc cassé un peu froissée, et se ferme par sa croix.
Future<void> showTripNotebookEditor(BuildContext context, TripId tripId) {
  final container = tripContainer(tripId);
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        clipBehavior: Clip.antiAlias,
        backgroundColor: _NotebookPaper.paper,
        child: SizedBox.expand(
          child: CustomPaint(
            // Peint une fois : la grille qui défile au-dessus ne le
            // redessine pas.
            painter: _NotebookPaper(),
            isComplex: true,
            willChange: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.notebookTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: context.l10n.commonClose,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ContentGridPicker(container: container),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Une feuille de carnet, peinte plutôt que chargée : un blanc cassé, des
/// plis à peine marqués, et le grain des fibres du papier. Le hasard est
/// figé (graine fixe) : la feuille est la même à chaque ouverture.
class _NotebookPaper extends CustomPainter {
  static const paper = Color(0xFFF6F2E8);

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
              tint.withValues(alpha: light ? 0.5 : 0.1),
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
      ..color = Colors.white.withValues(alpha: 0.6)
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
  bool shouldRepaint(_NotebookPaper old) => false;
}
