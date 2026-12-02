// map_engine/lib/src/domain/map_hit.dart  (à exporter depuis map_engine.dart)
import 'package:domain_core/domain_core.dart';

import 'package:map_engine/src/domain/objects/map_objects.dart';
import 'package:trip_application/trip_application.dart';

/// Résultat d'un hit-test : l'objet touché ET l'endroit précis sur lui.
///
/// [point] vaut :
/// - le centre de l'objet pour un objet ponctuel (poignée de départ/arrivée,
///   waypoint) : le point « accroché », pas la position brute du doigt ;
/// - la projection du pointeur sur le tracé pour une ligne (section de route).
///
/// C'est exactement ce qu'il faut pour poser une ancre de route :
///   SectionAnchor(id: section.id, position: hit.point)
///   EndpointAnchor(endpoint: ..., position: hit.point)
///
/// Le moteur de gestes continue de raisonner sur [object] (identité stable,
/// comparable d'un événement à l'autre) ; [point] est un instantané pris au
/// moment du hit-test.
///
sealed class MapHit {
  const MapHit();
  WorldOffset get point;
}

final class HitGeo extends MapHit {
  const HitGeo(this.point);
  @override
  final WorldOffset point;
}

/// Information propre à l'item touché, calculée au moment du hit-test.
sealed class HitDetail {
  const HitDetail();
}

/// Position continue sur la géométrie de la route (même repère que
/// `MobilitySpanFields.startIndex`) : partie entière = index du point,
/// partie décimale = avancement vers le suivant.
final class RouteHitDetail extends HitDetail {
  const RouteHitDetail(this.position);
  final double position;
}

/// Touche sur un jour de la route : où, et dans quel morceau (span de
/// mobilité) du jour.
final class DayRunHitDetail extends HitDetail {
  const DayRunHitDetail(this.position, this.spanId);

  /// Même repère que [RouteHitDetail.position].
  final double position;
  final SpanId spanId;
}

/// Arrivée de la route quand un tracé non validé la prolonge : la position de
/// l'arrivée sur la polyligne continue des deux. Sa présence dit que le
/// marqueur est une poignée de frontière, et non de sélection de portion.
final class FrontierHitDetail extends HitDetail {
  const FrontierHitDetail(this.position);
  final double position;
}

final class HitObject<T extends MapObject> extends MapHit {
  const HitObject({required this.object, required this.point, this.detail});
  final T object;
  @override
  final WorldOffset point;
  final HitDetail? detail;

  HitObject<R>? narrow<R extends MapObject>() {
    final o = object;
    return o is R
        ? HitObject<R>(object: o, point: point, detail: detail)
        : null;
  }
}

/// Point du segment [a, b] le plus proche de [p] (tout en coordonnées monde).
WorldOffset nearestPointOnSegment(WorldOffset a, WorldOffset b, WorldOffset p) {
  final ab = b.value - a.value;
  final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
  if (len2 == 0) return a;
  final ap = p.value - a.value;
  final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / len2).clamp(0.0, 1.0);
  return WorldOffset(a.value + ab * t);
}
