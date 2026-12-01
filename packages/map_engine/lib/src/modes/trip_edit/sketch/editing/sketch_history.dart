import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_action.dart';

/// Historique d'actions du tracé avec curseur undo/redo.
///
/// Immutable : chaque mutation renvoie une nouvelle instance.
/// [resolve] reconstruit la liste de points à partir des actions.
final class SketchHistory {
  const SketchHistory._({
    required this.actions,
    required this.cursor,
  });

  /// Historique vide.
  static const empty = SketchHistory._(actions: [], cursor: 0);

  /// Actions empilées, de la plus ancienne à la plus récente.
  final List<SketchAction> actions;

  /// Index après la dernière action active.
  /// `cursor == actions.length` : pas d'undo en attente.
  /// `cursor < actions.length` : les actions après le curseur sont annulées.
  final int cursor;

  /// Nombre d'actions actives.
  int get activeCount => cursor;

  bool get canUndo => cursor > 0;
  bool get canRedo => cursor < actions.length;

  /// Empile une action. Les actions annulées (après le curseur) sont perdues.
  SketchHistory push(SketchAction action) {
    final trimmed = cursor < actions.length
        ? actions.sublist(0, cursor)
        : actions;
    return SketchHistory._(
      actions: [...trimmed, action],
      cursor: cursor + 1,
    );
  }

  /// Annule la dernière action active.
  SketchHistory undo() {
    if (!canUndo) return this;
    return SketchHistory._(actions: actions, cursor: cursor - 1);
  }

  /// Rétablit la dernière action annulée.
  SketchHistory redo() {
    if (!canRedo) return this;
    return SketchHistory._(actions: actions, cursor: cursor + 1);
  }

  /// Reconstruit la liste de points en rejouant les actions actives.
  ///
  /// [startPoint] est un point de départ optionnel (ex. l'origine de la route
  /// quand le tracé commence à l'origine).
  List<WorldOffset> resolve({WorldOffset? startPoint}) {
    var result = <WorldOffset>[
      if (startPoint != null) startPoint,
    ];

    for (var i = 0; i < cursor; i++) {
      final action = actions[i];
      switch (action) {
        case AppendAction():
          result = [...result, ...action.points];
        case EraseAction():
          final keep = math.max(0, result.length - action.count);
          result = result.sublist(0, keep);
        case SnapAction():
          result = [
            if (startPoint != null) startPoint,
            ...action.path,
          ];
      }
    }
    return result;
  }
}
