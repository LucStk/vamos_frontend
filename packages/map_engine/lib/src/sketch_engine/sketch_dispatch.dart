import 'package:map_engine/src/mode_engine/app_scope.dart';
import 'package:map_engine/src/mode_engine/dispatch.dart';
import 'package:map_engine/src/mode_engine/transition.dart';
import 'package:map_engine/src/sketch_engine/sketch_scope.dart';
import 'package:trip_application/trip_application.dart';

/// Ce qu'un geste veut dire pour le tracé, porté jusqu'à son engine dans le
/// tour du geste.
final class SketchDispatch extends Dispatch {
  const SketchDispatch(this.tripId, this.intent);

  final TripId tripId;

  /// Ce que le geste veut dire. Une méthode de l'engine, pas un calcul : tout
  /// ce qui demande de connaître le tracé se décide dans l'engine.
  final void Function(SketchScope sketch) intent;

  @override
  void handle(AppCommandScope scope) => intent(scope.forTrip(tripId).sketch);
}

/// Dit à l'engine du tracé ce que ce geste veut dire, sans rien changer
/// d'autre. Pour l'enchaîner à un changement de mode ou d'overlay, voir
/// [SketchDispatch] et `dispatching`.
Transition sketching(
  TripId tripId,
  void Function(SketchScope sketch) intent,
) => Transition.stay().dispatching(SketchDispatch(tripId, intent));

/// Se décide sur le tracé tel qu'il est en ce moment.
///
/// Réservé aux modes qui ont un choix à faire — partir ou rester, calculer ou
/// non. Un geste qui ne fait qu'agir passe par [sketching] : il n'a pas besoin
/// de savoir ce qu'il y a.
Transition withSketch(
  TripId tripId,
  Transition? Function(SketchEngine sketch) build,
) => Transition.withScope((scope) => build(scope.forTrip(tripId).sketch.engine));
