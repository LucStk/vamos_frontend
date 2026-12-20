import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:path_editor/path_editor.dart';
import 'package:trip_application/src/waypoint/domain/domain.dart';

/// Un geste de l'édition, tel qu'Annuler et Rétablir le voient.
sealed class EditStep {
  const EditStep();
}

/// Un geste du crayon, de la gomme ou d'une suppression de calques
/// (`SketchEditor`), tel que l'historique du voyage le range.
final class SketchEditStep extends EditStep {
  const SketchEditStep(this.step);

  final SketchStep step;
}

/// Un pin déplacé : où il était, où il est.
final class PinMoveStep extends EditStep {
  const PinMoveStep({required this.pin, required this.from, required this.to});

  final PinId pin;
  final LatLng from;
  final LatLng to;
}

/// Une étape modifiée — déplacée, renommée, d'une autre nature : telle
/// qu'elle était, telle qu'elle est.
///
/// Pas les haltes : réduire leurs nuits supprime des notes de journée, que
/// Rétablir ne saurait pas rendre.
final class WaypointStep extends EditStep {
  const WaypointStep({required this.before, required this.after});

  final WaypointFields before;
  final WaypointFields after;
}

/// Ce qu'on écrit d'un pin, hors de sa position.
typedef PinText = ({String title, String description, WaypointKind? kind});

/// Un pin réécrit : son titre, sa description et sa nature, avant et après.
final class PinEditStep extends EditStep {
  const PinEditStep({
    required this.pin,
    required this.before,
    required this.after,
  });

  final PinId pin;
  final PinText before;
  final PinText after;
}

/// Un geste sur les calques — les ranger, en composer, en suivre un, en
/// oublier une composition : leur photo avant, et après.
final class LayerStep extends EditStep {
  const LayerStep({required this.before, required this.after});

  /// Le pas d'historique d'un geste de `LayerEditor`.
  LayerStep.of(LayerChange change)
    : before = change.before,
      after = change.after;

  final LayerSnapshot before;
  final LayerSnapshot after;
}

/// L'historique commun du crayon, de la gomme, des calques et des pins
/// déplacés.
typedef TripEditHistory = EditHistory<EditStep>;

/// L'historique d'un voyage en édition : ce que tous ses éditeurs — tracés,
/// calques, pins, étapes — y rangent, et qui les rejoue.
///
/// Comme les autres éditeurs, un mixin que l'application monte en lui
/// fournissant de quoi rejouer chaque sorte de pas.
mixin TripHistory on HistoryRunner<EditStep> implements SketchRecorder {
  /// Remet sur l'appareil les tracés de [step] (voir `SketchEditor`).
  Future<void> replaySketch(SketchStep step, {required bool back});

  /// Pose le pin [pin] en [to], ici et au serveur.
  Future<void> movePin(PinId pin, LatLng to);

  /// Remet les calques comme [snapshot] les montre (voir `LayerEditor`).
  Future<void> restoreLayers(LayerSnapshot snapshot);

  /// Redonne à l'étape [waypoint] ces champs, ici et au serveur.
  Future<void> setWaypoint(WaypointFields waypoint);

  /// Redonne au pin [pin] ce texte, ici et au serveur.
  Future<void> setPinText(PinId pin, PinText text);

  @override
  void recordSketches(SketchStep step) => record(SketchEditStep(step));

  /// Remet les tracés de [step], puis les calques qui ont changé avec eux.
  Future<void> _replaySketch(SketchStep step, {required bool back}) async {
    await replaySketch(step, back: back);
    if (step.layers case final layers?) {
      await restoreLayers(back ? layers.before : layers.after);
    }
  }

  /// Retient une étape modifiée, si elle l'a vraiment été.
  void recordWaypoint(WaypointFields before, WaypointFields after) {
    if (WaypointChanges.between(before, after).isEmpty) return;
    recordAfter(WaypointStep(before: before, after: after));
  }

  /// Retient un pin réécrit, s'il l'a vraiment été.
  void recordPinText(PinId pin, PinText before, PinText after) {
    if (before == after) return;
    recordAfter(PinEditStep(pin: pin, before: before, after: after));
  }

  @override
  Future<void> replay(EditStep step, {required bool back}) => switch (step) {
    SketchEditStep(:final step) => _replaySketch(step, back: back),
    PinMoveStep(:final pin, :final from, :final to) => movePin(
      pin,
      back ? from : to,
    ),
    LayerStep(:final before, :final after) => restoreLayers(
      back ? before : after,
    ),
    WaypointStep(:final before, :final after) => setWaypoint(
      back ? before : after,
    ),
    PinEditStep(:final pin, :final before, :final after) => setPinText(
      pin,
      back ? before : after,
    ),
  };
}
