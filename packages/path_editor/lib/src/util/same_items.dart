/// Deux listes qui disent la même chose, élément par élément.
///
/// À la main : `package:collection` n'est pas une dépendance de ce paquet, et
/// une égalité de liste ne justifie pas de l'ajouter.
bool sameItems<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
