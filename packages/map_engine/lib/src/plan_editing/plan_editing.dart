// Ce que les modes disent à l'éditeur de plan, dans le tour du geste.
//
// L'éditeur lui-même vit dans `trip_application` — `PlanEditor`, à côté de
// `RouteEditor` —, et l'application le monte sur un provider. Ici il n'y a que
// le chemin : une intention (`editingPlan`) ou une lecture (`withPlan`), et le
// dispatch qui les porte.
//
// Les modes du tracé restent des modes, sous `modes/trip_edit/sketch` ; ceux
// des plans gardés sous `modes/trip_edit/plan`.

export "plan_dispatch.dart";
