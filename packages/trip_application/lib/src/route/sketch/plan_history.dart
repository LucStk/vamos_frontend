import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un geste sur les plans gardés, tel qu'Annuler et Rétablir le voient : les
/// plans du voyage avant, et après.
///
/// Des photos plutôt que des actions à rejouer : le crayon et la gomme
/// touchent le même graphe de façons très différentes, et revenir en arrière
/// n'a alors qu'à remettre une photo sur l'appareil.
final class PlanStep {
  const PlanStep({required this.before, required this.after});

  final List<StoredSketch> before;
  final List<StoredSketch> after;
}

/// L'historique commun du crayon et de la gomme.
///
/// Immutable : chaque mutation rend une nouvelle instance.
final class PlanHistory {
  const PlanHistory._(this._done, this._undone);

  static const empty = PlanHistory._([], []);

  /// Au-delà, les plus anciens gestes s'oublient : chaque pas garde tous les
  /// plans du voyage, deux fois.
  static const limit = 50;

  final List<PlanStep> _done;
  final List<PlanStep> _undone;

  bool get canUndo => _done.isNotEmpty;
  bool get canRedo => _undone.isNotEmpty;

  /// Le pas qu'Annuler défera, null s'il n'y en a pas.
  PlanStep? get toUndo => _done.lastOrNull;

  /// Le pas que Rétablir refera, null s'il n'y en a pas.
  PlanStep? get toRedo => _undone.lastOrNull;

  /// Retient un geste. Ce qui avait été annulé est perdu.
  PlanHistory recorded(PlanStep step) {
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
