import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/camera/map_camera.dart';
import 'package:map_engine/src/domain/map_hit.dart';
import 'package:map_engine/src/domain/objects/route/route_elements.dart';
import 'package:trip_application/trip_application.dart';

/// D'où part un tracé : un endroit de la route, ou un sommet d'un tracé gardé.
///
/// Les deux donnent un point à l'écran, mais seul le premier veut dire quelque
/// chose pour le serveur : une branche part d'un tracé qui n'est pas encore une
/// route, donc elle ne peut pas être ajoutée au voyage telle quelle. C'est
/// [toRouteAnchor] qui le dit, en rendant null.
sealed class SketchAnchor {
  const SketchAnchor();

  /// Où l'ancre est, en coordonnées monde.
  WorldOffset get point;

  /// L'ancre telle que le serveur la comprend, null s'il n'en sait rien.
  RouteAnchor? toRouteAnchor(MapCameraReader camera);
}

/// Ancre sur la route : le résultat d'un hit-test, tel quel.
final class RouteSketchAnchor extends SketchAnchor {
  const RouteSketchAnchor(this.hit);

  final HitObject<RouteElements> hit;

  @override
  WorldOffset get point => hit.point;

  @override
  RouteAnchor toRouteAnchor(MapCameraReader camera) =>
      hit.toRouteAnchor(camera);

  @override
  bool operator ==(Object other) =>
      other is RouteSketchAnchor && other.hit == hit;

  @override
  int get hashCode => hit.hashCode;
}

/// Ancre sur un tracé gardé : le sommet [vertex] de la polyligne de l'arête
/// [edgeId], dans le plan [planId].
///
/// Un tracé qui part de là est une branche : l'enregistrer coupe l'arête à ce
/// sommet et l'y accroche (`StoredSketch.forkedAt`).
final class PlanSketchAnchor extends SketchAnchor {
  const PlanSketchAnchor({
    required this.planId,
    required this.edgeId,
    required this.vertex,
    required this.point,
  });

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// Sommet visé, dans le repère de la polyligne de l'arête — celui qu'indexent
  /// ses calques.
  final int vertex;

  @override
  final WorldOffset point;

  /// Le serveur ne connaît pas les plans : une branche ne se valide pas seule,
  /// il faut d'abord que ce dont elle part devienne de la route.
  @override
  RouteAnchor? toRouteAnchor(MapCameraReader camera) => null;

  @override
  bool operator ==(Object other) =>
      other is PlanSketchAnchor &&
      other.planId == planId &&
      other.edgeId == edgeId &&
      other.vertex == vertex;

  @override
  int get hashCode => Object.hash(planId, edgeId, vertex);
}
