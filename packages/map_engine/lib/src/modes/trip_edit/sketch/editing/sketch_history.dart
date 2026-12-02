import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/modes/trip_edit/sketch/editing/sketch_action.dart';
import 'package:trip_application/trip_application.dart';

/// Début d'une portion de géométrie homogène dans une liste de points.
///
/// Même convention que le calque d'édition côté serveur : la portion court de
/// [startIndex] au début de la suivante, et la première commence à 0.
final class SourceSpan {
  const SourceSpan(this.startIndex, this.source);

  final int startIndex;
  final GeometrySource source;

  @override
  bool operator ==(Object other) =>
      other is SourceSpan &&
      other.startIndex == startIndex &&
      other.source == source;

  @override
  int get hashCode => Object.hash(startIndex, source);

  @override
  String toString() => 'SourceSpan($startIndex, ${source.name})';
}

/// Tracé rejoué : ses points, et la provenance de chaque portion.
final class ResolvedSketch {
  const ResolvedSketch({required this.points, required this.sources});

  static const empty = ResolvedSketch(points: [], sources: []);

  final List<WorldOffset> points;

  /// Ordonnées par [SourceSpan.startIndex], la première à 0. Vide si et
  /// seulement si [points] est vide.
  final List<SourceSpan> sources;

  /// [sources] avec une portion de [source] ouverte au bout des points : ce
  /// que deviendrait la provenance si l'on prolongeait le tracé.
  List<SourceSpan> opening(GeometrySource source) =>
      _opened(sources, points.length, source);
}

/// [sources] avec une portion de [source] ouverte à [at].
///
/// Deux portions voisines de même provenance n'en font qu'une, comme le
/// `merges` du calque d'édition côté serveur.
List<SourceSpan> _opened(
  List<SourceSpan> sources,
  int at,
  GeometrySource source,
) {
  if (sources.isEmpty) return [SourceSpan(0, source)];
  if (sources.last.source == source) return sources;
  return [...sources, SourceSpan(at, source)];
}

/// Historique d'actions du tracé avec curseur undo/redo.
///
/// Immutable : chaque mutation renvoie une nouvelle instance.
/// [resolve] reconstruit les points ET leur provenance à partir des actions.
final class SketchHistory {
  const SketchHistory._({required this.actions, required this.cursor});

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
    return SketchHistory._(actions: [...trimmed, action], cursor: cursor + 1);
  }

  /// Annule la dernière action active.
  SketchHistory undo() =>
      canUndo ? SketchHistory._(actions: actions, cursor: cursor - 1) : this;

  /// Rétablit la dernière action annulée.
  SketchHistory redo() =>
      canRedo ? SketchHistory._(actions: actions, cursor: cursor + 1) : this;

  /// Rejoue les actions actives.
  ///
  /// [startPoint] est le point qui ouvre le tracé, quand l'ancre de départ en
  /// fait partie (l'origine d'un voyage sans route). Il survit à un recalage :
  /// le tracé doit continuer de partir exactement de l'origine.
  ResolvedSketch resolve({WorldOffset? startPoint}) {
    var points = <WorldOffset>[?startPoint];
    var sources = <SourceSpan>[
      if (startPoint != null) const SourceSpan(0, GeometrySource.drawn),
    ];

    for (var i = 0; i < cursor; i++) {
      switch (actions[i]) {
        case AppendAction(points: final added):
          sources = _opened(sources, points.length, GeometrySource.drawn);
          points = [...points, ...added];
        case EraseAction(count: final count):
          final keep = math.max(0, points.length - count);
          points = points.sublist(0, keep);
          sources = [
            for (final span in sources)
              if (span.startIndex < keep) span,
          ];
        case SnapAction(sections: final sections):
          points = <WorldOffset>[?startPoint];
          sources = <SourceSpan>[];
          for (final section in sections) {
            if (section.points.isEmpty) continue;
            // Le point d'ouverture rejoint la première portion : la provenance
            // d'une portion vaut pour les segments qu'elle couvre, et le
            // premier part du point d'ouverture.
            sources = _opened(sources, points.length, section.source);
            points = [...points, ...section.points];
          }
      }
    }

    // Invariant : des points sans provenance n'existent pas (un recalage sans
    // aucune portion utilisable laisse le seul point d'ouverture).
    if (points.isNotEmpty && sources.isEmpty) {
      sources = [const SourceSpan(0, GeometrySource.drawn)];
    }
    return ResolvedSketch(points: points, sources: sources);
  }

  @override
  bool operator ==(Object other) =>
      other is SketchHistory &&
      other.cursor == cursor &&
      const ListEquality<SketchAction>().equals(other.actions, actions);

  @override
  int get hashCode => Object.hash(cursor, Object.hashAll(actions));
}
