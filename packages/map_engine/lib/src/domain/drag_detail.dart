sealed class DragDetail {
  const DragDetail();
}

/// Position continue sur la géométrie de la route (même repère que `startIndex`).
final class RouteDragDetail extends DragDetail {
  const RouteDragDetail(this.position);
  final double position;
}

/// Position continue sur la polyligne route + tracé non validé, mise bout à
/// bout : au-delà de l'arrivée actuelle, c'est du tracé.
///
/// Portée par le marqueur d'arrivée quand un tracé le prolonge — c'est alors
/// la poignée qui décide jusqu'où la route va.
final class FrontierDragDetail extends DragDetail {
  const FrontierDragDetail(this.position);
  final double position;
}
