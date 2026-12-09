import 'package:trip_application/src/route/application/sketch_projector.dart';
import 'package:trip_application/src/route/domain/route.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';
import 'package:trip_application/src/route/domain/route_points.dart';
import 'package:trip_application/src/route/domain/spans/mobility_span.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_history.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Du plan gardé vers le tampon d'édition.
///
/// C'est ici que l'on revient du monde des données vers celui de l'écran :
/// des latitudes vers les coordonnées monde, par le pont du projecteur. Ce qu'une ancre
/// désigne, en revanche, se traduit sans lui — c'est tout l'intérêt de la
/// garder séparée de sa position.
extension StoredSketchRestore on StoredSketch {
  /// Le tracé de [edge], prêt à être adopté par l'éditeur.
  ///
  /// Une arête qui part d'un nœud libre est une branche : son ancre désigne
  /// alors ce nœud, et non un élément de la route. Elle se redessine comme
  /// les autres, mais ne s'ajoute pas au voyage tant que ce dont elle part
  /// n'en est pas.
  SketchDraft draftOf(
    StoredEdge edge, {
    required SketchProjector projector,
    required RouteFields route,
  }) {
    final from = node(edge.from);
    final end = node(edge.to).anchor;

    return SketchDraft.restored(
      // Le tracé repris sait d'où il vient : ses prochains enregistrements
      // réécriront cette arête au lieu d'en créer une autre.
      target: (planId: id, edgeId: edge.id),
      startAnchor: switch (from.anchor) {
        final RouteAnchor anchor => _anchorHit(anchor, projector, route),
        // Un nœud libre : la branche repart d'où elle est accrochée.
        _ => PlanSketchAnchor(
          planId: id,
          spot: PlanNodeSpot(from.id),
          point: projector.toWorld(from.point!),
        ),
      },
      endAnchor: end == null ? null : _anchorHit(end, projector, route),
      opensAtAnchor: edge.opensAtAnchor,
      points: [
        for (final p in draftPointsOf(
          edge,
          onRoute: (a) => routePointOf(a, route),
        ))
          projector.toWorld(p),
      ],
      sources: [
        for (final s in edge.draftSources) SketchSpan(s.startIndex, s.value),
      ],
      mobilities: [
        for (final s in edge.draftMobilities) SketchSpan(s.startIndex, s.value),
      ],
    );
  }
}

/// L'ancre de scène correspondant à une ancre de domaine, avec son point.
RouteSketchAnchor _anchorHit(
  RouteAnchor anchor,
  SketchProjector projector,
  RouteFields route,
) => RouteSketchAnchor(
  spot: switch (anchor) {
    StartRouteAnchor() => const RouteStartSpot(),
    EndRouteAnchor() => const RouteEndSpot(),
    // `SpanId` est plus large que la clé de la piste de modalité : on la
    // resserre, la section visée étant une section de modalité.
    SectionAnchor(:final sectionId) => RouteSectionSpot(
      MobilitySpanId(sectionId.value),
    ),
  },
  point: projector.toWorld(routePointOf(anchor, route)),
);
