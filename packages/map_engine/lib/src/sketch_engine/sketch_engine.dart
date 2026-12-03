// L'engine du tracé, côté moteur : le contrat avec l'application qui le monte
// (`SketchScope`), et ce que les modes lui disent dans le tour du geste
// (`sketching`, `withSketch`).
//
// L'état et les règles vivent dans `trip_application/src/route/sketch`, où ils
// s'éprouvent sans moteur ni carte ; l'application les monte sur un provider,
// qui traduit les coordonnées et écrit sur l'appareil. Les modes du tracé
// restent des modes, sous `modes/trip_edit/sketch`.

export "sketch_dispatch.dart";
export "sketch_scope.dart";
