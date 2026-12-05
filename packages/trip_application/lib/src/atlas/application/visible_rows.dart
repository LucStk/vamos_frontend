import 'dart:math' as math;

/// Les lignes visibles d'une liste à hauteur de ligne fixe.
///
/// La bibliothèque de l'Atlas impose une hauteur de ligne fixe pour cette
/// seule raison : la fenêtre visible devient de l'arithmétique, au lieu de
/// demander à chaque ligne si elle est à l'écran. C'est cette fenêtre qui
/// décide des tracés dessinés sur la planche.
///
/// [last] est inclus. Une liste vide, ou un défilement au-delà de la fin,
/// renvoie une fenêtre vide (`last < first`).
({int first, int last}) visibleRows({
  required double scrollOffset,
  required double viewportHeight,
  required double rowHeight,
  required int count,
}) {
  if (count <= 0 || rowHeight <= 0 || viewportHeight <= 0) {
    return (first: 0, last: -1);
  }
  final top = math.max(scrollOffset, 0.0);
  final first = (top / rowHeight).floor();
  if (first >= count) return (first: count, last: count - 1);

  final last = ((top + viewportHeight) / rowHeight).ceil() - 1;
  return (first: first, last: math.min(last, count - 1));
}
