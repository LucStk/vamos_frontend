// Ce que les modes disent à l'éditeur de tracé, dans le tour du geste.
//
// L'éditeur lui-même vit dans le noyau `path_editor` — `SketchEditor` —, et
// l'application le monte sur un provider. Ici il n'y a que
// le chemin : une intention (`editingSketch`) ou une lecture (`withSketch`), et le
// dispatch qui les porte.
//
// Les modes du tracé restent des modes, sous `modes/trip_edit/sketch` ; ceux
// des tracés gardés sous `modes/trip_edit/sketch`.

export "sketch_dispatch.dart";
