import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';

/// Entre le tampon d'édition et sa forme durable.
///
/// C'est ici que l'on quitte le monde de l'écran pour celui des données :
/// coordonnées monde vers [LatLng], et ancres de scène ([SketchAnchor], le
/// résultat d'un hit-test) vers ancres de domaine ([RouteAnchor]). Les deux
/// conversions ont besoin de la caméra, d'où leur place dans l'application et
/// non dans `map_engine`.
extension SketchDraftStorage on SketchDraft {
  /// Forme durable du tracé.
  ///
  /// [mobility] s'applique à tout le tracé : l'outil n'en propose qu'une à la
  /// fois. Le modèle sauvegardé sait en porter plusieurs — ce sera à remplir le
  /// jour où l'on pourra changer de modalité en pleine saisie.
  StoredSketch toStored({
    required Id<StoredSketch> id,
    required MapCameraReader camera,
    required MobilityType mobility,
    String? title,
    DateTime? updatedAt,
  }) => StoredSketch(
    id: id,
    title: title,
    points: [for (final p in points) camera.worldOffsetToLatLng(p)],
    sources: [for (final s in sources) StoredSpan(s.startIndex, s.source)],
    mobilities: points.isEmpty
        ? const []
        : [StoredSpan(0, mobility)],
    start: startAnchor.toRouteAnchor(camera),
    end: endAnchor?.toRouteAnchor(camera),
    opensAtAnchor: opensAtAnchor,
    updatedAt: updatedAt ?? DateTime.now(),
  );
}

extension StoredSketchRestore on StoredSketch {
  /// Remet le tracé en coordonnées monde, prêt pour `sketchDraftSlot`.
  ///
  /// [route] replace les ancres d'extrémité, qui ne portent pas de position :
  /// le départ et l'arrivée sont là où la route est **maintenant**. Une ancre
  /// de section garde la sienne, donc le tracé reste au bon endroit même si la
  /// route a changé ; c'est le serveur qui refusera la section disparue à la
  /// validation (`INVALID_ANCHOR`).
  SketchDraft toDraft({
    required TripId tripId,
    required MapCameraReader camera,
    required RouteFields route,
  }) => SketchDraft.restored(
    startAnchor: _anchorHit(start, tripId, camera, route),
    endAnchor: switch (end) {
      final anchor? => _anchorHit(anchor, tripId, camera, route),
      null => null,
    },
    opensAtAnchor: opensAtAnchor,
    points: [for (final p in points) camera.latLngToWorldOffset(p)],
    sources: [for (final s in sources) SourceSpan(s.startIndex, s.value)],
  );
}

/// L'objet de scène correspondant à une ancre de domaine, avec son point.
SketchAnchor _anchorHit(
  RouteAnchor anchor,
  TripId tripId,
  MapCameraReader camera,
  RouteFields route,
) => switch (anchor) {
  StartRouteAnchor() => HitObject<RouteElements>(
    object: MapTripStart(tripId),
    point: camera.latLngToWorldOffset(route.startPoint),
  ),
  // Une route sans point : son arrivée est son origine.
  EndRouteAnchor() => HitObject<RouteElements>(
    object: MapTripEnd(tripId),
    point: camera.latLngToWorldOffset(
      route.geometry.isEmpty ? route.startPoint : route.geometry.last,
    ),
  ),
  SectionAnchor(:final sectionId, :final position) => HitObject<RouteElements>(
    // `SpanId` est plus large que la clé du calque de modalité : on la
    // resserre, la section visée étant une section de modalité.
    object: MapMobilitySpan(
      id: MobilitySpanId(sectionId.value),
      tripId: tripId,
    ),
    point: camera.latLngToWorldOffset(position),
  ),
};
