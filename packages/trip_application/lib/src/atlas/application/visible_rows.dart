import 'dart:math' as math;

/// Les cartes visibles d'une grille à hauteur de ligne fixe.
///
/// La bibliothèque de l'Atlas impose une hauteur de ligne fixe pour cette
/// seule raison : la fenêtre visible devient de l'arithmétique, au lieu de
/// demander à chaque carte si elle est à l'écran. C'est cette fenêtre qui
/// décide des tracés dessinés sur la planche.
///
/// [count] cartes sont rangées par [columns] sur chaque ligne ; la fenêtre
/// donne des indices de **cartes**, lignes visibles entières : une ligne à
/// moitié à l'écran compte avec toutes ses cartes.
///
/// [last] est inclus. Une grille vide, ou un défilement au-delà de la fin,
/// renvoie une fenêtre vide (`last < first`).
({int first, int last}) visibleRows({
  required double scrollOffset,
  required double viewportHeight,
  required double rowHeight,
  required int count,
  int columns = 1,
}) {
  if (count <= 0 || rowHeight <= 0 || viewportHeight <= 0 || columns <= 0) {
    return (first: 0, last: -1);
  }
  final top = math.max(scrollOffset, 0.0);
  final first = (top / rowHeight).floor() * columns;
  if (first >= count) return (first: count, last: count - 1);

  final lastRow = ((top + viewportHeight) / rowHeight).ceil() - 1;
  return (first: first, last: math.min((lastRow + 1) * columns - 1, count - 1));
}
