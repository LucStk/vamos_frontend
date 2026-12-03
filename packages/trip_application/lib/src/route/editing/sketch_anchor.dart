import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/spans/mobility_span.dart';
import 'package:trip_application/src/route/domain/stored_sketch.dart';

/// Ce qu'une ancre de tracé désigne sur la route.
///
/// La position géographique n'en fait pas partie : une section est désignée par
/// son id, et c'est l'écriture — qui tient la caméra — qui dit où sur elle.
/// Sans cette séparation, la mémoire d'une session d'édition dépendrait de la
/// caméra, donc du zoom.
sealed class RouteSpot {
  const RouteSpot();
}

/// L'origine du voyage.
final class RouteStartSpot extends RouteSpot {
  const RouteStartSpot();

  @override
  bool operator ==(Object other) => other is RouteStartSpot;

  @override
  int get hashCode => (RouteStartSpot).hashCode;
}

/// L'arrivée de la route.
final class RouteEndSpot extends RouteSpot {
  const RouteEndSpot();

  @override
  bool operator ==(Object other) => other is RouteEndSpot;

  @override
  int get hashCode => (RouteEndSpot).hashCode;
}

/// Un point d'une section de la route, désignée par son id.
final class RouteSectionSpot extends RouteSpot {
  const RouteSectionSpot(this.sectionId);

  final MobilitySpanId sectionId;

  @override
  bool operator ==(Object other) =>
      other is RouteSectionSpot && other.sectionId == sectionId;

  @override
  int get hashCode => sectionId.hashCode;
}

/// D'où part un tracé, et où cette ancre est à l'écran.
///
/// Les deux sortes donnent un point, mais seule la première veut dire quelque
/// chose pour le serveur : une branche part d'un tracé qui n'est pas encore une
/// route, donc elle ne peut pas être ajoutée au voyage telle quelle.
sealed class SketchAnchor {
  const SketchAnchor({required this.point});

  /// Où l'ancre est, en coordonnées monde.
  final WorldOffset point;
}

/// Ancre sur la route.
final class RouteSketchAnchor extends SketchAnchor {
  const RouteSketchAnchor({required this.spot, required super.point});

  final RouteSpot spot;

  // Comparé sur la position, pas sur l'objet qui la porte : `WorldOffset` n'a
  // pas d'égalité de valeur, et deux ancres au même endroit sont la même.
  @override
  bool operator ==(Object other) =>
      other is RouteSketchAnchor &&
      other.spot == spot &&
      other.point.value == point.value;

  @override
  int get hashCode => Object.hash(spot, point.value);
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
    required super.point,
  });

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;

  /// Sommet visé, dans le repère de la polyligne de l'arête — celui
  /// qu'indexent ses calques.
  final int vertex;

  @override
  bool operator ==(Object other) =>
      other is PlanSketchAnchor &&
      other.planId == planId &&
      other.edgeId == edgeId &&
      other.vertex == vertex;

  @override
  int get hashCode => Object.hash(planId, edgeId, vertex);
}
