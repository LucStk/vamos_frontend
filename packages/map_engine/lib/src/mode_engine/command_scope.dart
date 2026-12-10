/// Ce que l'application prête aux effets et aux dispatchs des modes.
///
/// Le moteur ne sait pas ce qu'il y a dedans : chaque famille de modes en
/// déclare la forme (par exemple `AppCommandScope` dans `trip_map_modes`),
/// et ses commandes la reçoivent telle quelle.
abstract interface class CommandScope {}
