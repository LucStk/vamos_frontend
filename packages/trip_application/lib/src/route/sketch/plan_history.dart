import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/route/application/layers_repository.dart';
import 'package:trip_application/src/route/sketch/stored_composition.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';
import 'package:trip_application/src/waypoint/domain/domain.dart';

/// Un geste de l'édition, tel qu'Annuler et Rétablir le voient.
sealed class EditStep {
  const EditStep();
}

/// Un geste sur les plans gardés : les seuls plans qu'il a touchés, avant
/// et après.
///
/// Des photos plutôt que des actions à rejouer : le crayon et la gomme
/// touchent le même graphe de façons très différentes, et revenir en arrière
/// n'a alors qu'à remettre une photo sur l'appareil.
final class PlanStep extends EditStep {
  const PlanStep(this.changes);

  /// Les plans qui diffèrent entre [before] et [after], tous les plans du
  /// voyage de part et d'autre. Vide si le geste n'a rien changé.
  factory PlanStep.between(
    List<StoredSketch> before,
    List<StoredSketch> after,
  ) {
    final was = {for (final p in before) p.id: p};
    final now = {for (final p in after) p.id: p};
    return PlanStep([
      for (final id in {...was.keys, ...now.keys})
        if (!_sameContent(was[id], now[id])) Change(was[id], now[id]),
    ]);
  }

  final List<Change<StoredSketch>> changes;

  bool get isEmpty => changes.isEmpty;
}

/// Même tracé, à la date de modification près.
bool _sameContent(StoredSketch? a, StoredSketch? b) {
  if (a == null || b == null) return a == b;
  String text(StoredSketch p) =>
      jsonEncode({...p.toJson()}..remove('updatedAt'));
  return text(a) == text(b);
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

/// Ce que l'historique retient des calques pris comme un tout : leur ordre,
/// et les compositions avec celle qui est suivie.
///
/// Pas le masquage : montrer ou cacher un calque, c'est de l'affichage, et
/// Annuler ne doit pas y revenir.
typedef LayerSnapshot = ({
  List<String> order,
  List<StoredComposition> compositions,
  List<LayerFolder> folders,
});

/// Un geste sur les calques — les ranger, en composer, en suivre un, en
/// oublier une composition : leur photo avant, et après.
final class LayerStep extends EditStep {
  const LayerStep({required this.before, required this.after});

  final LayerSnapshot before;
  final LayerSnapshot after;
}

/// L'historique commun du crayon, de la gomme, des calques et des pins
/// déplacés.
typedef PlanHistory = EditHistory<EditStep>;

/// L'historique d'un voyage en édition : ce que tous ses éditeurs — plans,
/// calques, pins, étapes — y rangent, et qui les rejoue.
///
/// Comme les autres éditeurs, un mixin que l'application monte en lui
/// fournissant de quoi rejouer chaque sorte de pas.
mixin TripHistory on HistoryRunner<EditStep> {
  /// Remet sur l'appareil les plans de [step] (voir `PlanEditor`).
  Future<void> replayPlan(PlanStep step, {required bool back});

  /// Pose le pin [pin] en [to], ici et au serveur.
  Future<void> movePin(PinId pin, LatLng to);

  /// Remet les calques comme [snapshot] les montre (voir `LayerEditor`).
  Future<void> restoreLayers(LayerSnapshot snapshot);

  /// Redonne à l'étape [waypoint] ces champs, ici et au serveur.
  Future<void> setWaypoint(WaypointFields waypoint);

  /// Redonne au pin [pin] ce texte, ici et au serveur.
  Future<void> setPinText(PinId pin, PinText text);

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
    PlanStep() => replayPlan(step, back: back),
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
