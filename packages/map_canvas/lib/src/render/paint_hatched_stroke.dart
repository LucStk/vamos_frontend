import 'dart:math';
import 'dart:ui';

import 'package:map_canvas/src/domain/draw_command/draw_command.dart';
import 'package:map_canvas/src/render/paint_pass.dart';

/// Garde-fou : au-delà, on ne dessine que le trait plein.
const _maxHatchLines = 3000;

void paintHatchedStroke(PaintPass p, DrawHatchedStroke c) {
  final canvas = p.canvas;
  final z = p.zoomScale!;
  final w = c.widthPx / z;
  final edge = c.edgePx / z;
  final path = p.detailed(c.path);

  // Zone de travail : emprise du trait, limitée à ce qui est visible.
  final bounds = path.getBounds().inflate(w / 2 + 1 / z);
  final visible = canvas.getLocalClipBounds();
  final area = visible.isFinite ? bounds.intersect(visible) : bounds;
  if (area.isEmpty) return;

  canvas.saveLayer(area, p.layerPaint);

  // Trait plein : contour sombre, puis remplissage clair un peu plus fin.
  final stroke = p.strokePaint
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;
  canvas.drawPath(
    path,
    stroke
      ..color = c.edgeColor
      ..strokeWidth = w,
  );
  canvas.drawPath(
    path,
    stroke
      ..color = c.fillColor
      ..strokeWidth = max(w - 2 * edge, 0),
  );

  // Barres "/" : droites x + y = k * step + phase.
  // step = pas perpendiculaire (spacingPx) converti sur l'axe x + y (× √2).
  var step = c.spacingPx / z * sqrt2;

  // kMin - 1 : une barre de plus à gauche, sinon un vide apparaît au bord
  // à mesure que la phase avance.
  var kMin = ((area.left + area.top) / step).floor() - 1;
  var kMax = ((area.right + area.bottom) / step).ceil();

  // À faible zoom, le nombre de barres peut exploser. On élargit le pas
  // pour garder au plus _maxHatchLines barres au lieu de tout abandonner.
  if (kMax - kMin > _maxHatchLines) {
    step = (area.right + area.bottom - area.left - area.top) / _maxHatchLines;
    kMin = ((area.left + area.top) / step).floor() - 1;
    kMax = ((area.right + area.bottom) / step).ceil();
  }

  // Modulo : la phase ne dérive pas, et reste dans [0, step[.
  final phase = (c.hatchPhasePx / z * sqrt2) % step;

  {
    final lines = Path();
    for (var k = kMin; k <= kMax; k++) {
      final s = k * step + phase;
      lines
        ..moveTo(area.left, s - area.left)
        ..lineTo(area.right, s - area.right);
    }
    canvas.drawPath(
      lines,
      p.hatchPaint
        ..style = PaintingStyle.stroke
        ..strokeWidth = c.hatchWidthPx / z
        ..color = c.hatchColor
        ..isAntiAlias = true
        ..blendMode = BlendMode.srcATop, // seulement là où le trait existe
    );
  }

  canvas.restore();
}
