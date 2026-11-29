import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:sketch_matching/sketch_matching.dart';

/// Un morceau du tracé recalé localement (prototype), par-dessus le trait :
/// violet là où il suit des voies, gris fin là où il garde le dessin. Rien à
/// toucher dessus.
final class LocalMatchItem extends LineItem {
  LocalMatchItem({required this.worldSegments, required this.matched});

  @override
  final MapSketchSegment object = const MapSketchSegment();

  @override
  final List<WorldSegment> worldSegments;

  final bool matched;

  @override
  bool get isHitTestable => false;

  @override
  ScreenLength get visualRadius => 2.px;

  @override
  ScreenLength get hitRadius => 0.px;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) => DrawPath(
    path: path,
    style: Stroke(
      matched ? Colors.deepPurple.shade400 : Colors.grey.shade600,
      width: matched ? 4.px : 2.px,
      cap: StrokeCap.round,
      join: StrokeJoin.round,
    ),
  );
}

List<LocalMatchItem> localMatchItems(
  MatchResult? result,
  MapCameraReader camera,
) => [
  for (final s in result?.sections ?? const <MatchedSection>[])
    if (s.points.length >= 2)
      LocalMatchItem(
        worldSegments: projectLine(s.points, camera.latLngToWorldOffset),
        matched: s.matched,
      ),
];
