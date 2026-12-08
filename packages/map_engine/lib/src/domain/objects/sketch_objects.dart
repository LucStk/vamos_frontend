import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:trip_application/trip_application.dart';

final class MapSketchSegment extends MapObject {
  const MapSketchSegment();

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapSketchSegment;

  @override
  int get hashCode => (MapSketchSegment).hashCode;
}

final class MapSketchPencil extends MapObject {
  const MapSketchPencil();

  @override
  bool get isDraggable => true;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapSketchPencil;
  @override
  int get hashCode => (MapSketchPencil).hashCode;
}

/// Une arête d'un plan gardé, telle qu'on la touche sur la carte.
///
/// Désigne le plan ET l'arête : un plan peut en avoir plusieurs, et c'est une
/// arête que l'on reprend ou que l'on écarte, pas le plan entier.
final class MapPlanEdge extends MapObject {
  const MapPlanEdge({
    required this.tripId,
    required this.planId,
    required this.edgeId,
  });

  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// On la désigne d'un toucher, et on la glisse pour en sélectionner une
  /// portion (`SelectPlanMode`). Dans l'outil « Tracer », ce geste ne mène à
  /// rien : le crayon ne part que de la route.
  @override
  bool get isDraggable => true;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapPlanEdge && other.edgeId == edgeId && other.tripId == tripId;

  @override
  int get hashCode => Object.hash(tripId, edgeId, MapPlanEdge);
}

/// La gomme, sous le doigt : en gommant, toute la carte se saisit comme elle.
///
/// Ce n'est pas un objet dessiné. Le test de toucher la rend à la place de
/// tout le reste tant que la gomme est en main (`SketchErasing`).
final class MapEraser extends MapObject {
  const MapEraser();

  @override
  bool get isDraggable => true;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapEraser;

  @override
  int get hashCode => (MapEraser).hashCode;
}
