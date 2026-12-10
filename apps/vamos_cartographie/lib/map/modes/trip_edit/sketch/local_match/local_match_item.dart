import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:sketch_matching/sketch_matching.dart';

/// Un morceau du tracé recalé localement (prototype), par-dessus le trait.
///
/// Là où il suit des voies, le violet n'est plus que le pourtour : le cœur
/// garde la couleur de la mobilité, sinon le recalage effacerait de l'écran
/// celle dans laquelle on est en train de dessiner. Là où il garde le dessin,
/// un gris fin. Rien à toucher dessus.
final class LocalMatchItem extends LineItem {
  LocalMatchItem({
    required this.worldSegments,
    required this.matched,
    this.tint,
  });

  /// Couleur de la mobilité en cours. Null : le violet seul.
  final Color? tint;

  @override
  final MapSketchSegment object = const MapSketchSegment();

  @override
  final List<WorldSegment> worldSegments;

  final bool matched;

  @override
  bool get isHitTestable => false;

  @override
  ScreenLength get visualRadius => matched ? 3.5.px : 1.px;

  @override
  ScreenLength get hitRadius => 0.px;

  static Stroke _stroke(Color color, double width) => Stroke(
    color,
    width: width.px,
    cap: StrokeCap.round,
    join: StrokeJoin.round,
  );

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    if (!matched) {
      return DrawPath(path: path, style: _stroke(Colors.grey.shade600, 2));
    }
    final violet = Colors.deepPurple.shade400;
    return DrawGroup([
      DrawPath(path: path, style: _stroke(violet, 7)),
      DrawPath(path: path, style: _stroke(tint ?? violet, 4)),
    ]);
  }
}

/// Les morceaux recalés, à la couleur de la mobilité en cours.
///
/// Une seule couleur pour tout l'aperçu : le recalage travaille sur le tracé
/// vivant, et c'est la mobilité du crayon qu'il s'agit de ne pas perdre de
/// vue. Les portions déjà dessinées gardent la leur sur le trait, en dessous.
List<LocalMatchItem> localMatchItems(
  MatchResult? result,
  MapCameraReader camera, {
  Color? tint,
}) => [
  for (final s in result?.sections ?? const <MatchedSection>[])
    if (s.points.length >= 2)
      LocalMatchItem(
        worldSegments: projectLine(s.points, camera.latLngToWorldOffset),
        matched: s.matched,
        tint: tint,
      ),
];
