import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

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
    this.draggable = true,
  });

  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// Le crayon en main part d'elle quand on la glisse. Sans lui (voir
  /// [held]), la glisser déplace la carte : elle ne prend pas le crayon.
  final bool draggable;

  @override
  bool get isDraggable => draggable;

  /// La même arête, que le doigt ne saisit pas : on la touche, mais la
  /// glisser déplace la carte.
  MapPlanEdge get held => MapPlanEdge(
    tripId: tripId,
    planId: planId,
    edgeId: edgeId,
    draggable: false,
  );

  /// Elle ne suit pas le doigt : elle reste donc sous lui, et le trait qui en
  /// part peut y revenir.
  @override
  bool get isMovedByDrag => false;

  /// Le crayon y revient : elle est collante sous le doigt qui trace (voir
  /// `SketchEdition.onDragging`).
  @override
  bool get isDropTarget => true;

  @override
  bool operator ==(Object other) =>
      other is MapPlanEdge && other.edgeId == edgeId && other.tripId == tripId;

  @override
  int get hashCode => Object.hash(tripId, edgeId, MapPlanEdge);
}

/// Le bout libre d'une arête gardée : invisible, mais large sous le doigt.
///
/// Glisser de là prolonge l'arête au lieu d'y greffer une branche : c'est par
/// là qu'on reprend un tracé pour en dessiner la suite.
final class MapPlanTip extends MapObject {
  const MapPlanTip({
    required this.tripId,
    required this.planId,
    required this.edgeId,
  });

  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  @override
  bool get isDraggable => true;

  @override
  bool get isMovedByDrag => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapPlanTip && other.edgeId == edgeId && other.tripId == tripId;

  @override
  int get hashCode => Object.hash(tripId, edgeId, MapPlanTip);
}

/// Un nœud d'un plan gardé (départ libre, fourche, bout) : seulement montré,
/// pour voir comment le tracé est fait. Il ne se touche pas.
final class MapPlanNode extends MapObject {
  const MapPlanNode({
    required this.tripId,
    required this.planId,
    required this.nodeId,
  });

  final TripId tripId;
  final Id<StoredSketch> planId;
  final Id<StoredNode> nodeId;

  @override
  bool get isHitTestable => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapPlanNode &&
      other.planId == planId &&
      other.nodeId == nodeId &&
      other.tripId == tripId;

  @override
  int get hashCode => Object.hash(tripId, planId, nodeId, MapPlanNode);
}

/// La gomme, sous le doigt : en gommant, un tracé gardé se saisit comme elle.
///
/// Le test de toucher la rend à la place du tracé touché tant que la gomme
/// est en main (`SketchErasing`) ; ailleurs, le doigt déplace la carte. Elle
/// se dessine sous le doigt pendant qu'il frotte.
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

/// Un point d'un calque ligne : le glisser le déplace, le toucher ouvre son
/// menu dans l'outil Lignes.
///
/// Ses bouts ([tip]) se saisissent même sans l'outil, et le bout d'une autre
/// ligne les attire : lâché dessus, les deux lignes n'en font qu'une.
final class MapLineVertex extends MapObject {
  const MapLineVertex({
    required this.planId,
    required this.edgeId,
    required this.index,
    this.tip = false,
  });

  final Id<StoredSketch> planId;

  /// L'arête unique de la ligne : c'est elle qu'on désigne en saisissant un
  /// de ses points.
  final Id<StoredEdge> edgeId;
  final int index;

  /// Le premier ou le dernier point de la ligne.
  final bool tip;

  @override
  bool get isDraggable => true;

  /// L'outil le montre sous le doigt : la carte ne le déplace pas.
  @override
  bool get isMovedByDrag => false;

  /// Un bout attire le bout glissé d'une autre ligne.
  @override
  bool get isDropTarget => tip;

  @override
  bool operator ==(Object other) =>
      other is MapLineVertex && other.planId == planId && other.index == index;

  @override
  int get hashCode => Object.hash(planId, index, MapLineVertex);
}

/// Le milieu du segment [index] d'un calque ligne : le glisser y ajoute un
/// point.
final class MapLineMidpoint extends MapObject {
  const MapLineMidpoint({
    required this.planId,
    required this.edgeId,
    required this.index,
  });

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;
  final int index;

  @override
  bool get isDraggable => true;

  @override
  bool get isMovedByDrag => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) =>
      other is MapLineMidpoint &&
      other.planId == planId &&
      other.index == index;

  @override
  int get hashCode => Object.hash(planId, index, MapLineMidpoint);
}

/// Ce que l'outil Lignes montre sans qu'on le touche : le premier point
/// posé, le segment qui suit le doigt.
final class MapLineDraft extends MapObject {
  const MapLineDraft();

  @override
  bool get isHitTestable => false;

  @override
  bool get isDropTarget => false;

  @override
  bool operator ==(Object other) => other is MapLineDraft;

  @override
  int get hashCode => (MapLineDraft).hashCode;
}
