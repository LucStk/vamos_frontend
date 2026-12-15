import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';

/// Le carnet du voyage, en bas à gauche de l'écran : un petit carnet à
/// spirale. Le toucher ouvre le contenu du voyage — à lire pour un lecteur, à
/// composer pour son auteur : c'est l'écran qui choisit ([onTap]).
class TripNotebookButton extends StatelessWidget {
  const TripNotebookButton({
    super.key,
    required this.tooltip,
    required this.onTap,
  });

  static const size = Size(70, 45);

  /// Marge autour du carnet et des boutons du bas de l'écran.
  static const margin = 12.0;

  /// Hauteur à laisser libre au-dessus du bas de l'écran : le carnet et sa
  /// marge.
  static const clearance = 45.0 + 2 * margin;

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
            cover: scheme.primary,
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

/// Un carnet vu de face, à l'italienne, sa spirale en haut.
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
      w * 0.24,
      h * 0.45,
      w * 0.72,
      h * 0.78,
      const Radius.circular(2),
    );
    canvas.drawRRect(labelRect, Paint()..color = label);
    final line = Paint()
      ..color = ink
      ..strokeWidth = 1;
    for (final y in [h * 0.56, h * 0.67]) {
      canvas.drawLine(Offset(w * 0.29, y), Offset(w * 0.67, y), line);
    }

    // La spirale : un trou dans la couverture, et l'anneau qui passe
    // par-dessus le bord.
    const rings = 8;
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
/// Un dialog qui couvre presque tout l'écran, sur une page de cahier, et se
/// ferme par sa croix.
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
            painter: _NotebookPaper(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                _NotebookPaper.margin + 12,
                8,
                8,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Carnet du voyage',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Fermer',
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

/// Une page de cahier, peinte plutôt que chargée : papier crème, lignes
/// bleues, marge rouge, et les trous de la reliure le long du bord gauche.
class _NotebookPaper extends CustomPainter {
  static const paper = Color(0xFFFBF7EC);

  /// Distance de la marge au bord gauche.
  static const margin = 44.0;

  static const _lineGap = 28.0;
  static const _firstLine = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF9CB8D9).withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var y = _firstLine; y < size.height; y += _lineGap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas.drawLine(
      const Offset(margin, 0),
      Offset(margin, size.height),
      Paint()
        ..color = const Color(0xFFE08A8A).withValues(alpha: 0.8)
        ..strokeWidth = 1.5,
    );
    // Les trous de la reliure, régulièrement espacés.
    final hole = Paint()..color = const Color(0xFFE6E0D2);
    final rim = Paint()
      ..color = const Color(0xFFCFC6B2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var y = 36.0; y < size.height - 16; y += 56) {
      canvas.drawCircle(Offset(18, y), 6, hole);
      canvas.drawCircle(Offset(18, y), 6, rim);
    }
  }

  @override
  bool shouldRepaint(_NotebookPaper old) => false;
}
