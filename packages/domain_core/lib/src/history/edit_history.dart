/// Une entité gardée, telle qu'un geste l'a trouvée et telle qu'il l'a
/// laissée. null : absente de ce côté-là (créée, ou supprimée).
///
/// Annuler remet [before], Rétablir remet [after] : c'est tout ce qu'un
/// historique a besoin de savoir d'un geste, quel qu'il soit.
final class Change<T extends Object> {
  const Change(this.before, this.after);

  final T? before;
  final T? after;

  /// Ce qu'Annuler ([back]) ou Rétablir remettent.
  T? side({required bool back}) => back ? before : after;
}

/// Une pile d'Annuler / Rétablir, de pas [S] quelconques.
///
/// Elle ne sait ni ce que sont ses pas, ni comment les rejouer : l'éditeur
/// qui la tient s'en charge. Immutable : chaque mutation rend une nouvelle
/// instance.
final class EditHistory<S> {
  const EditHistory._(this._done, this._undone);

  const EditHistory.empty()
    : _done = const <Never>[],
      _undone = const <Never>[];

  /// Au-delà, les plus anciens pas s'oublient.
  static const limit = 50;

  final List<S> _done;
  final List<S> _undone;

  bool get canUndo => _done.isNotEmpty;
  bool get canRedo => _undone.isNotEmpty;

  /// Le pas qu'Annuler défera, null s'il n'y en a pas.
  S? get toUndo => _done.lastOrNull;

  /// Le pas que Rétablir refera, null s'il n'y en a pas.
  S? get toRedo => _undone.lastOrNull;

  /// Retient un pas. Ce qui avait été annulé est perdu.
  EditHistory<S> recorded(S step) {
    final done = [..._done, step];
    return EditHistory._(
      done.length > limit ? done.sublist(done.length - limit) : done,
      const [],
    );
  }

  EditHistory<S> undone() => canUndo
      ? EditHistory._(_done.sublist(0, _done.length - 1), [
          ..._undone,
          _done.last,
        ])
      : this;

  EditHistory<S> redone() => canRedo
      ? EditHistory._([
          ..._done,
          _undone.last,
        ], _undone.sublist(0, _undone.length - 1))
      : this;
}
