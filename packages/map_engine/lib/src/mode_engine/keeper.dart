/// Ce qui garde hors de la mémoire ce qu'un geste vient de produire.
///
/// Le moteur ne lui passe rien et ne sait pas ce qui est gardé : il dit qu'une
/// transition s'arrête sur un état qui mérite le disque, et le gardien va
/// chercher lui-même ce qu'il doit écrire. C'est l'engine du tracé qui le
/// fournit aujourd'hui — voir `editSketch`.
///
/// Le prévenir ne passe pas par la file d'effets. Un geste de dessin modifie
/// l'état dans son propre tour, et l'écriture qui s'ensuit n'a pas à attendre
/// derrière un appel réseau.
abstract interface class Keeper {
  /// L'état vient de s'arrêter sur un point qui mérite le disque.
  void keep();
}
