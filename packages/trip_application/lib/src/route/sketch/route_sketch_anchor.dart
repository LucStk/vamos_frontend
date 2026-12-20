import 'package:path_editor/path_editor.dart';
import 'package:trip_application/src/route/domain/spans/mobility_span.dart';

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

/// Ancre sur la route : le seul départ de tracé qui veut dire quelque chose
/// pour le serveur. Une branche ([StoredSketchAnchor]) part d'un tracé qui
/// n'est pas encore une route, donc elle ne peut pas être ajoutée au voyage
/// telle quelle.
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
