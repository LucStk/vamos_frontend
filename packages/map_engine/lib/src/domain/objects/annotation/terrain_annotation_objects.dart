import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:trip_application/trip_application.dart';

/// Marqueur d'annotation de terrain sur la carte.
///
/// Non interactif : c'est un indicateur visuel uniquement, pas un objet
/// que l'utilisateur peut toucher ou déplacer.
final class MapTerrainAnnotation extends MapObject {
  final MapAnnotationId id;
  const MapTerrainAnnotation({required this.id});

  @override
  bool get isDraggable => false;
  @override
  bool get isHitTestable => false;
  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapTerrainAnnotation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
