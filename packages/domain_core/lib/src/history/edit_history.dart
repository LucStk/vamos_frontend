import 'package:domain_core/src/runtime/state_writer.dart';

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

/// Le moteur d'un historique : sa pile, et la file où passent les écritures
/// des éditeurs qui l'alimentent.
///
/// Une seule file pour tous : Annuler attend les écritures en cours, et un
/// pas se range à la suite de celles qui le précèdent. Le moteur ne sait pas
/// rejouer un pas : [replay] le dit pour lui.
mixin HistoryRunner<S> implements StateWriter<EditHistory<S>> {
  /// Défait ([back]) ou refait [step].
  Future<void> replay(S step, {required bool back});

  /// Signale l'échec d'un travail de la file, que rien n'attend.
  void reportFailure(String what, Object error, StackTrace stack);

  Future<void> _queue = Future.value();

  /// Ce qui est en file. L'édition ne l'attend pas — c'est tout l'intérêt —,
  /// mais un test, lui, doit pouvoir.
  Future<void> get settled => _queue;

  /// Fait [work] après tout ce qui est déjà en file.
  void after(Future<void> Function() work) {
    _queue = _queue.then((_) => work()).catchError((
      Object e,
      StackTrace stack,
    ) {
      // Garder une édition est une commodité : l'échouer ne doit pas
      // interrompre l'édition.
      reportFailure('Édition non gardée', e, stack);
    });
  }

  /// Retient [step], tout de suite. Ce qui avait été annulé est perdu.
  void record(S step) => state = state.recorded(step);

  /// Retient [step] après ce qui est en file : un geste fait juste avant
  /// garde sa place, avant lui.
  void recordAfter(S step) => after(() async => record(step));

  /// Oublie ce qu'on pouvait annuler et rétablir.
  void forget() {
    if (state.canUndo || state.canRedo) state = EditHistory<S>.empty();
  }

  void undo() => after(() => _travel(back: true));

  void redo() => after(() => _travel(back: false));

  Future<void> _travel({required bool back}) async {
    final step = back ? state.toUndo : state.toRedo;
    if (step == null) return;
    await replay(step, back: back);
    state = back ? state.undone() : state.redone();
  }
}
