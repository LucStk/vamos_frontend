import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/stored_sketch.dart';

/// D'où part un tracé, et où cette ancre est à l'écran.
///
/// Le noyau ne connaît qu'une sorte d'ancre, [PlanSketchAnchor] : une branche
/// qui part d'un tracé gardé. Les autres (sur la route, pour l'app) sont
/// déclarées par ceux qui s'en servent, et l'éditeur ne fait que les garder.
abstract class SketchAnchor {
  const SketchAnchor({required this.point});

  /// Où l'ancre est, en coordonnées monde.
  final WorldOffset point;
}

/// Ce qu'une ancre désigne sur un tracé gardé.
///
/// Deux choses, et c'est toute la différence entre naître et revenir : un
/// sommet d'une arête, où une branche neuve viendra se greffer, ou un nœud du
/// plan, où une branche est déjà accrochée.
sealed class PlanSpot {
  const PlanSpot();
}

/// Le sommet [vertex] de la polyligne de l'arête [edgeId].
///
/// Un tracé qui part de là est une branche neuve : l'enregistrer coupe
/// l'arête à ce sommet et l'y accroche (`StoredSketch.forkedAt`).
final class PlanVertexSpot extends PlanSpot {
  const PlanVertexSpot({required this.edgeId, required this.vertex});

  final Id<StoredEdge> edgeId;

  /// Sommet visé, dans le repère de la polyligne de l'arête — celui
  /// qu'indexent ses pistes.
  final int vertex;

  @override
  bool operator ==(Object other) =>
      other is PlanVertexSpot &&
      other.edgeId == edgeId &&
      other.vertex == vertex;

  @override
  int get hashCode => Object.hash(edgeId, vertex);
}

/// Un nœud du plan, où une branche est déjà accrochée.
///
/// C'est par là qu'une branche gardée se reprend : elle ne fourche plus rien,
/// elle repart d'où elle part déjà.
final class PlanNodeSpot extends PlanSpot {
  const PlanNodeSpot(this.nodeId);

  final Id<StoredNode> nodeId;

  @override
  bool operator ==(Object other) =>
      other is PlanNodeSpot && other.nodeId == nodeId;

  @override
  int get hashCode => nodeId.hashCode;
}

/// Ancre sur un tracé gardé : ce que [spot] désigne dans le plan [planId].
///
/// Un tracé qui part de là est une branche : le serveur n'en sait rien tant
/// que ce dont elle part n'est pas devenu de la route.
final class PlanSketchAnchor extends SketchAnchor {
  const PlanSketchAnchor({
    required this.planId,
    required this.spot,
    required super.point,
  });

  final Id<StoredSketch> planId;
  final PlanSpot spot;

  @override
  bool operator ==(Object other) =>
      other is PlanSketchAnchor && other.planId == planId && other.spot == spot;

  @override
  int get hashCode => Object.hash(planId, spot);
}
