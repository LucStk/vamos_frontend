import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/mode_engine/app_scope.dart';
import 'package:map_engine/src/mode_engine/dispatch.dart';
import 'package:map_engine/src/mode_engine/transition.dart';
import 'package:trip_application/trip_application.dart';

/// Ce qu'un geste veut dire pour le plan, porté jusqu'à son éditeur dans le
/// tour du geste.
final class PlanDispatch extends Dispatch {
  const PlanDispatch(this.tripId, this.intent);

  final TripId tripId;

  /// Ce que le geste veut dire. Une intention de l'éditeur, pas un calcul :
  /// tout ce qui demande de connaître le tracé se décide là-bas.
  final void Function(PlanEditor plan) intent;

  @override
  void handle(AppCommandScope scope) =>
      intent(scope.forTrip(tripId).planEditor);
}

/// Dit à l'éditeur de plan ce que ce geste veut dire, sans rien changer
/// d'autre. Pour l'enchaîner à un changement de mode ou d'overlay, voir
/// [PlanDispatch] et `dispatching`.
Transition editingPlan(
  TripId tripId,
  void Function(PlanEditor plan) intent,
) => Transition.stay().dispatching(PlanDispatch(tripId, intent));

/// Se décide sur le tracé tel qu'il est en ce moment.
///
/// Réservé aux modes qui ont un choix à faire — partir ou rester, calculer ou
/// non. Un geste qui ne fait qu'agir passe par [editingPlan] : il n'a pas
/// besoin de savoir ce qu'il y a.
Transition withPlan(
  TripId tripId,
  Transition? Function(PlanStore plan) build,
) => Transition.withScope(
  (scope) => build(scope.forTrip(tripId).planEditor.state),
);

/// Le doigt de la gomme passe par [points] : l'éditeur efface ce qu'il frôle,
/// à moins de [radiusPx] pixels à l'écran.
///
/// Un dispatch à lui parce que le rayon est en pixels : seule la caméra sait
/// ce qu'il vaut sur la carte.
final class RubDispatch extends Dispatch {
  const RubDispatch(
    this.tripId,
    this.points, {
    required this.radiusPx,
    this.lifts = false,
  });

  final TripId tripId;
  final List<WorldOffset> points;
  final double radiusPx;

  /// Le doigt se lève aussitôt : un simple appui.
  final bool lifts;

  @override
  void handle(AppCommandScope scope) {
    final plan = scope.forTrip(tripId).planEditor
      ..rubThrough(points, radius: radiusPx / scope.camera.zoomScale);
    if (lifts) plan.endRub();
  }
}
