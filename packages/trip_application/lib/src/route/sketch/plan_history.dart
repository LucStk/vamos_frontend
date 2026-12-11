import 'dart:convert';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/route/sketch/stored_composition.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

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

/// Ce que l'historique retient des calques pris comme un tout : leur ordre,
/// et les compositions avec celle qui est suivie.
///
/// Pas le masquage : montrer ou cacher un calque, c'est de l'affichage, et
/// Annuler ne doit pas y revenir.
typedef LayerSnapshot = ({
  List<String> order,
  List<StoredComposition> compositions,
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
/// calques, pins — y rangent, et qui les rejoue.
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
  };
}
