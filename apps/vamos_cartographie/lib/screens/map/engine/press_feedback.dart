import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Le repère d'appui : autour du doigt, un anneau qui se referme le temps que
/// l'appui long se décide, et qui est plein juste quand la commande part.
///
/// Il est là pour dire que tenir est une commande, et non un tap qui aurait
/// raté. Il ne se montre pas tout de suite : le début de l'attente passe à
/// blanc, de quoi laisser un panoramique ou un tap filer sans le faire
/// clignoter. C'est [MapGestureBridge] qui le pose et l'efface : dès que le
/// doigt glisse, se lève, ou que la commande est partie.
class PressFeedback extends StatelessWidget {
  const PressFeedback({super.key, required this.at, required this.progress});

  /// Où le doigt s'est posé, en coordonnées locales de la carte.
  final Offset at;

  /// De 0 (l'appui commence) à 1 (l'appui long part).
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) =>
            CustomPaint(painter: _PressPainter(at, progress.value, color)),
      ),
    );
  }
}

class _PressPainter extends CustomPainter {
  _PressPainter(this.at, this.t, this.color);

  final Offset at;
  final double t;
  final Color color;

  /// Plus large que le doigt, qui cacherait l'anneau.
  static const _radius = 52.0;

  /// Part de l'attente laissée passer avant de se montrer. Le doigt qui part
  /// en panoramique a franchi son seuil bien avant, le repère ne s'affiche
  /// donc jamais pour lui.
  static const _appearAt = 0.4;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= _appearAt) return;
    // Le reste de l'attente, ramené sur 0..1 : l'anneau part donc vide et
    // arrive plein, et il arrive en fondu plutôt qu'en surgissant.
    final p = (t - _appearAt) / (1 - _appearAt);
    final fade = (p / 0.25).clamp(0.0, 1.0);

    // Le disque grandit et se teinte : l'appui « se pose ».
    canvas.drawCircle(
      at,
      _radius * (0.55 + 0.45 * p),
      Paint()..color = color.withValues(alpha: (0.10 + 0.12 * p) * fade),
    );
    // L'anneau se referme, départ en haut, dans le sens des aiguilles.
    canvas.drawArc(
      Rect.fromCircle(center: at, radius: _radius),
      -math.pi / 2,
      2 * math.pi * p,
      false,
      Paint()
        ..color = color.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PressPainter old) =>
      old.t != t || old.at != at || old.color != color;
}
