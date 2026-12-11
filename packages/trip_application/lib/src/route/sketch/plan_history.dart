import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/pin/domain/pin_model.dart';
import 'package:trip_application/src/route/sketch/stored_composition.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un geste de l'édition, tel qu'Annuler et Rétablir le voient.
sealed class EditStep {
  const EditStep();
}

/// Un geste sur les plans gardés : les plans du voyage avant, et après.
///
/// Des photos plutôt que des actions à rejouer : le crayon et la gomme
/// touchent le même graphe de façons très différentes, et revenir en arrière
/// n'a alors qu'à remettre une photo sur l'appareil.
final class PlanStep extends EditStep {
  const PlanStep({required this.before, required this.after});

  final List<StoredSketch> before;
  final List<StoredSketch> after;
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
///
/// Immutable : chaque mutation rend une nouvelle instance.
final class PlanHistory {
  const PlanHistory._(this._done, this._undone);

  static const empty = PlanHistory._([], []);

  /// Au-delà, les plus anciens gestes s'oublient : chaque pas garde tous les
  /// plans du voyage, deux fois.
  static const limit = 50;

  final List<EditStep> _done;
  final List<EditStep> _undone;

  bool get canUndo => _done.isNotEmpty;
  bool get canRedo => _undone.isNotEmpty;

  /// Le pas qu'Annuler défera, null s'il n'y en a pas.
  EditStep? get toUndo => _done.lastOrNull;

  /// Le pas que Rétablir refera, null s'il n'y en a pas.
  EditStep? get toRedo => _undone.lastOrNull;

  /// Retient un geste. Ce qui avait été annulé est perdu.
  PlanHistory recorded(EditStep step) {
    final done = [..._done, step];
    return PlanHistory._(
      done.length > limit ? done.sublist(done.length - limit) : done,
      const [],
    );
  }

  PlanHistory undone() => canUndo
      ? PlanHistory._(_done.sublist(0, _done.length - 1), [
          ..._undone,
          _done.last,
        ])
      : this;

  PlanHistory redone() => canRedo
      ? PlanHistory._([
          ..._done,
          _undone.last,
        ], _undone.sublist(0, _undone.length - 1))
      : this;
}
