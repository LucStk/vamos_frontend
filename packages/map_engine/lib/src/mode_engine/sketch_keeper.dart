/// Ce qui garde le tracé en cours hors de la mémoire.
///
/// L'engine du tracé : prévenu à chaque point d'arrêt d'un geste, il décide
/// seul quoi écrire — quel plan, quelle arête, ou l'oubli — et comment. Le
/// moteur ne lui passe rien : il sait où trouver le tracé.
///
/// Le prévenir ne passe pas par la file d'effets. Un geste de dessin modifie
/// le tracé dans son propre tour, et l'écriture qui s'ensuit n'a pas à
/// attendre derrière un appel réseau.
abstract interface class SketchKeeper {
  /// Le tracé vient de s'arrêter sur un état qui mérite le disque.
  void keepSketch();
}
