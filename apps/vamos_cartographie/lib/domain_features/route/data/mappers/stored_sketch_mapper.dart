import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

/// Où se trouve un nœud ancré à la route, maintenant.
///
/// Une ancre d'extrémité ne garde pas de position : le départ et l'arrivée
/// sont là où la route est au moment où l'on lit le plan. Une ancre de section
/// garde la sienne, donc le plan reste au bon endroit même si la route a
/// changé — et c'est le serveur qui refusera la section disparue à la
/// validation (`INVALID_ANCHOR`).
LatLng routePointOf(RouteAnchor anchor, RouteFields route) => switch (anchor) {
  StartRouteAnchor() => route.startPoint,
  // Une route sans point : son arrivée est son origine.
  EndRouteAnchor() =>
    route.geometry.isEmpty ? route.startPoint : route.geometry.last,
  SectionAnchor(:final position) => position,
};

/// Du plan gardé vers le tampon d'édition.
///
/// C'est ici que l'on revient du monde des données vers celui de l'écran :
/// [LatLng] vers coordonnées monde. Ce qu'une ancre désigne, en revanche, se
/// traduit sans caméra — c'est tout l'intérêt de la garder séparée de sa
/// position.
extension StoredSketchRestore on StoredSketch {
  /// Le tracé de [edge], prêt à être adopté par l'engine du tracé.
  ///
  /// Null si l'arête part d'un nœud libre : il faudra lire ce nœud comme une
  /// ancre de plan pour reprendre une branche.
  SketchDraft? draftOf(
    StoredEdge edge, {
    required MapCameraReader camera,
    required RouteFields route,
  }) {
    final start = node(edge.from).anchor;
    if (start == null) return null;
    final end = node(edge.to).anchor;

    return SketchDraft.restored(
      // Le tracé repris sait d'où il vient : ses prochains enregistrements
      // réécriront cette arête au lieu d'en créer une autre.
      target: (planId: id, edgeId: edge.id),
      startAnchor: _anchorHit(start, camera, route),
      endAnchor: end == null ? null : _anchorHit(end, camera, route),
      opensAtAnchor: edge.opensAtAnchor,
      points: [
        for (final p in draftPointsOf(
          edge,
          onRoute: (a) => routePointOf(a, route),
        ))
          camera.latLngToWorldOffset(p),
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
  MapCameraReader camera,
  RouteFields route,
) => RouteSketchAnchor(
  spot: switch (anchor) {
    StartRouteAnchor() => const RouteStartSpot(),
    EndRouteAnchor() => const RouteEndSpot(),
    // `SpanId` est plus large que la clé du calque de modalité : on la
    // resserre, la section visée étant une section de modalité.
    SectionAnchor(:final sectionId) => RouteSectionSpot(
      MobilitySpanId(sectionId.value),
    ),
  },
  point: camera.latLngToWorldOffset(routePointOf(anchor, route)),
);
