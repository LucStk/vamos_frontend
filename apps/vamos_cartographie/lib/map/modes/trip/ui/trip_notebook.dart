import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_carousel_picker.dart';
import 'package:vamos_cartographie/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le carnet du voyage : une feuille posée en bas de l'écran, sa spirale en
/// haut. Repliée, on n'en voit que la tête. La toucher, ou la tirer vers le
/// haut, l'ouvre sur le contenu du voyage, les blocs les uns sous les autres :
/// à lire pour un lecteur, à composer pour son auteur ([editable]). La
/// toucher de nouveau, ou la tirer vers le bas, la replie.
class TripNotebookSheet extends StatefulWidget {
  const TripNotebookSheet({
    super.key,
    required this.tripId,
    required this.editable,
  });

  /// La bande au-dessus des pages, où la spirale sort du papier.
  static const _rings = 12.0;

  /// La tête du carnet sous la spirale : son titre.
  static const _header = 52.0;

  /// Hauteur à laisser libre au-dessus de la zone système du bas de l'écran :
  /// le carnet replié.
  static const clearance = _rings + _header;

  final TripId tripId;
  final bool editable;

  @override
  State<TripNotebookSheet> createState() => _TripNotebookSheetState();
}

class _TripNotebookSheetState extends State<TripNotebookSheet> {
  /// Part de la hauteur disponible prise par le carnet ouvert : la carte
  /// reste visible au-dessus.
  static const _open = 0.85;

  final _controller = DraggableScrollableController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isOpen(double closed) =>
      _controller.isAttached && _controller.size > (closed + _open) / 2;

  void _toggle(double closed) => _controller.animateTo(
    _isOpen(closed) ? closed : _open,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final closed =
            ((TripNotebookSheet.clearance + bottom) / constraints.maxHeight)
                .clamp(0.0, _open);
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: DraggableScrollableSheet(
              controller: _controller,
              initialChildSize: closed,
              minChildSize: closed,
              maxChildSize: _open,
              snap: true,
              builder: (context, scroll) => _sheet(context, scroll, closed),
            ),
          ),
        );
      },
    );
  }

  Widget _sheet(BuildContext context, ScrollController scroll, double closed) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(
          top: TripNotebookSheet._rings,
          child: Material(
            elevation: kSheetElevation,
            color: _NotebookPaper.paper,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(
              // Peint une fois : les pages qui défilent au-dessus ne le
              // redessinent pas.
              painter: _NotebookPaper(),
              isComplex: true,
              willChange: false,
              child: CustomScrollView(
                controller: scroll,
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _HeaderDelegate(
                      controller: _controller,
                      isOpen: () => _isOpen(closed),
                      onTap: () => _toggle(closed),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(24, 8, 16, 24 + bottom),
                    sliver: ContentNotebook(
                      container: tripContainer(widget.tripId),
                      editable: widget.editable,
                      emptyHint: context.l10n.tripNoContentYet,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // La spirale par-dessus tout : un décor, que le doigt traverse.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: TripNotebookSheet._rings * 2,
          child: IgnorePointer(child: CustomPaint(painter: _SpiralPainter())),
        ),
      ],
    );
  }
}

/// La tête du carnet, qui reste en haut quand ses pages défilent : son
/// titre, et le sens où il va si on la touche.
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({
    required this.controller,
    required this.isOpen,
    required this.onTap,
  });

  /// Écouté : la flèche change de sens quand le carnet s'ouvre ou se replie.
  final DraggableScrollableController controller;
  final ValueGetter<bool> isOpen;
  final VoidCallback onTap;

  @override
  double get minExtent => TripNotebookSheet._header;

  @override
  double get maxExtent => TripNotebookSheet._header;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // Toute la hauteur annoncée, quel que soit le titre.
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _NotebookPaper.paper,
            // Le bord de la page arrachable, sous la spirale.
            border: Border(
              bottom: BorderSide(
                color: const Color(0xFF8C7B5E).withValues(alpha: 0.25),
              ),
            ),
          ),
          child: Padding(
            // Les trous de la spirale passent au-dessus du titre.
            padding: const EdgeInsets.fromLTRB(24, 14, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.notebookTitle,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => Icon(
                    isOpen() ? Icons.expand_more : Icons.expand_less,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_HeaderDelegate old) => old.controller != controller;
}

/// La spirale du carnet : des anneaux qui sortent du haut de la feuille et
/// replongent chacun dans son trou.
class _SpiralPainter extends CustomPainter {
  const _SpiralPainter();

  /// Écart voulu entre deux anneaux ; il s'ajuste à la largeur.
  static const _pitch = 22.0;
  static const _inset = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    const paperTop = TripNotebookSheet._rings;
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
  bool shouldRepaint(_SpiralPainter old) => false;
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
