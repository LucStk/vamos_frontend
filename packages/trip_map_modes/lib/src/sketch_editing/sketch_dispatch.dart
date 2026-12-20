import 'package:domain_core/domain_core.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:path_editor/path_editor.dart';

/// Ce qu'un geste veut dire pour le tracé, porté jusqu'à son éditeur dans le
/// tour du geste.
final class SketchDispatch extends Dispatch {
  const SketchDispatch(this.tripId, this.action);

  final TripId tripId;

  /// Ce que le geste veut dire. Une action de l'éditeur, pas un calcul :
  /// tout ce qui demande de connaître le tracé se décide dans sa transition.
  final SketchIntent action;

  @override
  void handle(AppCommandScope scope) =>
      scope.forTrip(tripId).sketchEditor.dispatch(action);
}

/// Dit à l'éditeur de tracé ce que ce geste veut dire, sans rien changer
/// d'autre. Pour l'enchaîner à un changement de mode ou d'overlay, voir
/// [SketchDispatch] et `dispatching`.
Transition editingSketch(TripId tripId, SketchIntent action) =>
    Transition.stay().dispatching(SketchDispatch(tripId, action));

/// Se décide sur le tracé tel qu'il est en ce moment.
///
/// Réservé aux modes qui ont un choix à faire — partir ou rester, calculer ou
/// non. Un geste qui ne fait qu'agir passe par [editingSketch] : il n'a pas
/// besoin de savoir ce qu'il y a.
Transition withSketch(
  TripId tripId,
  Transition? Function(SketchEditorState sketch) build,
) => Transition.withScope<AppCommandScope>(
  (scope) => build(scope.forTrip(tripId).sketchEditor.state),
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
    final sketch = scope.forTrip(tripId).sketchEditor
      ..dispatch(
        .rubThrough(points, radius: radiusPx / scope.camera.zoomScale),
      );
    if (lifts) sketch.dispatch(const .endRub());
  }
}
