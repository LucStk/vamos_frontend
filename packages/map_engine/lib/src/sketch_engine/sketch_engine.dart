// L'engine du tracé, côté moteur : l'état du tracé en cours — ses slots — et
// le dispatch qui le modifie dans le tour du geste (`editSketch`).
//
// Le modèle et ses décisions vivent dans `trip_application/src/route/sketch`,
// où ils s'éprouvent sans moteur ni carte. L'écriture sur l'appareil est
// fournie par l'application, à travers le port `Keeper`. Les modes du tracé
// restent des modes, sous `modes/trip_edit/sketch`.

export "sketch_draft_slot.dart";
export "sketch_mobility_slot.dart";
