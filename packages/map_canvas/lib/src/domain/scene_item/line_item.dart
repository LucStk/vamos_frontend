part of 'scene_item.dart';

abstract class LineItem extends SceneItem {
  List<WorldSegment> get worldSegments;

  /// Calculé au premier accès puis mis en cache. Valide tant que
  /// `worldSegments` ne change pas (c'est un `final` dans les items).
  late final Rect bounds = computeBounds(
    worldSegments.expand((s) => [s.$1.value, s.$2.value]),
  );

  @override
  bool isHitAt(WorldOffset p, double zoomScale) {
    final r = hitRadius.toWorld(zoomScale);
    if (!bounds.inflate(r).contains(p.value)) return false;
    return distanceToPolyline(p.value, worldSegments) <= r;
  }

  /// Les segments bout à bout forment un seul contour (un `moveTo` par
  /// rupture, pas par segment) : un contour par segment coûtait ses deux
  /// bouts à la tessellation et empêchait toute simplification. Avec ses
  /// niveaux de détail ([LodPath]), calculé au premier accès.
  late final Path path = LodPath.polylines(
    polylineRuns([for (final (a, b) in worldSegments) (a.value, b.value)]),
  );

  @override
  WorldOffset hitPoint(WorldOffset p) => worldSegments
      .map((s) => nearestPointOnSegment(s.$1, s.$2, p))
      .reduce(
        (a, b) => (a.value - p.value).distance <= (b.value - p.value).distance
            ? a
            : b,
      );
}
