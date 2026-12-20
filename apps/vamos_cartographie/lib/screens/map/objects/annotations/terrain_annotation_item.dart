import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:trip_application/trip_application.dart';

/// Couleur par type d'annotation.
const annotationColors = <AnnotationType, Color>{
  AnnotationType.undocumentedPath: Color(0xFF8D6E63), // brun
  AnnotationType.impassable: Color(0xFFE53935), // rouge
  AnnotationType.hazard: Color(0xFFFF8F00), // orange
  AnnotationType.scenic: Color(0xFF43A047), // vert
};

/// Point d'annotation de terrain affiché sur la carte.
///
/// Un disque plein coloré selon le type, cerclé de blanc pour le détacher
/// du fond de carte.
final class TerrainAnnotationItem extends PointItem {
  TerrainAnnotationItem({
    required this.object,
    required this.worldPosition,
    required this.annotationType,
  });

  @override
  final MapTerrainAnnotation object;

  @override
  final WorldOffset worldPosition;

  final AnnotationType annotationType;

  static const _radius = 6.0;
  static const _casingWidth = 1.5;
  static const _casingColor = Color(0xF2FFFFFF);

  @override
  ScreenLength get visualRadius => (_radius + _casingWidth).px;

  @override
  ScreenLength get hitRadius => 0.px; // non interactif

  @override
  int get zIndex => ZIndex.marker;

  @override
  DrawCommand toDrawCommand({
    MapPaintContext context = const MapPaintContext(),
  }) {
    final color = annotationColors[annotationType] ?? const Color(0xFFE53935);
    return DrawGroup([
      // Casing blanc
      DrawCircle(
        center: worldPosition,
        radius: (_radius + _casingWidth).px,
        style: Fill(_casingColor),
      ),
      // Disque coloré
      DrawCircle(
        center: worldPosition,
        radius: _radius.px,
        style: Fill(color),
      ),
    ]);
  }
}
