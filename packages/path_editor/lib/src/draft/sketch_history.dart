import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/draft/draft_step.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/util/same_items.dart';

/// Début d'une portion homogène dans une liste de points.
///
/// Même convention que les pistes de la route côté serveur : la portion court
/// de [startIndex] au début de la suivante, et la première commence à 0.
final class SketchSpan<T extends Object> {
  const SketchSpan(this.startIndex, this.value);

  final int startIndex;
  final T value;

  @override
  bool operator ==(Object other) =>
      other is SketchSpan<T> &&
      other.startIndex == startIndex &&
      other.value == value;

  @override
  int get hashCode => Object.hash(startIndex, value);

  @override
  String toString() => 'SketchSpan($startIndex, $value)';
}

/// Tracé rejoué : ses points, la provenance et la mobilité de chaque portion.
///
/// Deux pistes sur la même liste de points, comme la route côté serveur.
final class ResolvedSketch {
  const ResolvedSketch({
    required this.points,
    required this.sources,
    required this.mobilities,
  });

  static const empty = ResolvedSketch(points: [], sources: [], mobilities: []);

  final List<WorldOffset> points;

  /// D'où vient la géométrie de chaque portion. Ordonnées, la première à 0 ;
  /// vides si et seulement si [points] est vide.
  final List<SketchSpan<GeometrySource>> sources;

  /// Dans quelle mobilité chaque portion a été dessinée. Mêmes règles.
  final List<SketchSpan<MobilityType>> mobilities;

  /// Les deux pistes telles qu'elles seraient si l'on prolongeait le tracé dans
  /// [source] et [mobility] : une portion ouverte au bout des points.
  ResolvedSketch opening(GeometrySource source, MobilityType mobility) =>
      ResolvedSketch(
        points: points,
        sources: _opened(sources, points.length, source),
        mobilities: _opened(mobilities, points.length, mobility),
      );
}

/// [spans] avec une portion de [value] ouverte à [at].
///
/// Deux portions voisines de même valeur n'en font qu'une, comme le `merges`
/// des pistes côté serveur.
List<SketchSpan<T>> _opened<T extends Object>(
  List<SketchSpan<T>> spans,
  int at,
  T value,
) {
  if (spans.isEmpty) return [SketchSpan(0, value)];
  if (spans.last.value == value) return spans;
  return [...spans, SketchSpan(at, value)];
}

/// La valeur de [spans] au point [at]. Null s'il n'y en a pas.
T? _valueAt<T extends Object>(List<SketchSpan<T>> spans, int at) =>
    spans.where((s) => s.startIndex <= at).lastOrNull?.value;

/// [spans] vu depuis le point [at], qui en devient le premier.
List<SketchSpan<T>> _from<T extends Object>(
  List<SketchSpan<T>> spans,
  int at,
) => [
  if (_valueAt(spans, at) case final value?) SketchSpan(0, value),
  for (final span in spans)
    if (span.startIndex > at) SketchSpan(span.startIndex - at, span.value),
];

/// Historique d'actions du tracé avec curseur undo/redo.
///
/// Immutable : chaque mutation renvoie une nouvelle instance.
/// [resolve] reconstruit les points ET leur provenance à partir des actions.
final class SketchHistory {
  const SketchHistory._({required this.actions, required this.cursor});

  /// Historique vide.
  static const empty = SketchHistory._(actions: [], cursor: 0);

  /// Actions empilées, de la plus ancienne à la plus récente.
  final List<DraftStep> actions;

  /// Index après la dernière action active.
  /// `cursor == actions.length` : pas d'undo en attente.
  /// `cursor < actions.length` : les actions après le curseur sont annulées.
  final int cursor;

  /// Nombre d'actions actives.
  int get activeCount => cursor;

  bool get canUndo => cursor > 0;
  bool get canRedo => cursor < actions.length;

  /// Empile une action. Les actions annulées (après le curseur) sont perdues.
  SketchHistory push(DraftStep action) {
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

  /// Rejoue les actions actives, par-dessus [base].
  ///
  /// [base] est le tracé dont on part et que l'historique ne raconte pas :
  /// celui qui a été rechargé du disque. Sans elle, un tracé repris
  /// disparaîtrait au premier geste achevé, puisque son historique est vide.
  /// Les actions mordent dedans comme sur le reste : effacer y revient,
  /// annuler la rend telle quelle.
  ///
  /// [startPoint] est le point qui ouvre le tracé, quand l'ancre de départ en
  /// fait partie (l'origine d'un voyage sans route). Il survit à un recalage
  /// comme à un effacement : le voyage a une origine même sans route, et le
  /// tracé ne fait que repartir d'elle. La base, quand il y en a une, le
  /// contient déjà.
  ResolvedSketch resolve({
    WorldOffset? startPoint,
    ResolvedSketch base = ResolvedSketch.empty,
  }) {
    final fromBase = base.points.isNotEmpty;
    var points = fromBase ? [...base.points] : <WorldOffset>[?startPoint];
    var sources = fromBase
        ? [...base.sources]
        : <SketchSpan<GeometrySource>>[
            if (startPoint != null) const SketchSpan(0, GeometrySource.drawn),
          ];
    // Pas de mobilité amorcée : le point d'ouverture appartient au premier
    // geste, c'est donc la mobilité de ce geste qui couvre l'indice 0. En
    // amorcer une ici créerait une portion fantôme d'un seul segment.
    var mobilities = fromBase
        ? [...base.mobilities]
        : <SketchSpan<MobilityType>>[];

    for (var i = 0; i < cursor; i++) {
      switch (actions[i]) {
        case AppendStep(points: final added, mobility: final mobility):
          sources = _opened(sources, points.length, GeometrySource.drawn);
          mobilities = _opened(mobilities, points.length, mobility);
          points = [...points, ...added];
        case EraseStep(count: final count):
          // Le point d'ouverture n'est pas un point dessiné : c'est l'origine
          // du voyage, qui existe sans lui et que le tracé ne fait que
          // reprendre. Effacer ne peut donc pas l'emporter — le crayon
          // repartirait d'ailleurs.
          //
          // Le reste de la base, lui, s'efface comme tout : un tracé repris du
          // disque doit pouvoir être défait jusqu'à son ancre.
          final floor = startPoint == null ? 0 : 1;
          final keep = math.max(floor, points.length - count);
          points = points.sublist(0, keep);
          sources = [
            for (final span in sources)
              if (span.startIndex < keep) span,
          ];
          mobilities = [
            for (final span in mobilities)
              if (span.startIndex < keep) span,
          ];
        case SnapStep(:final sections, :final at, :final count):
          final after = at + count;
          final mobility = _valueAt(mobilities, at) ?? kDefaultMobility;
          final tail = points.sublist(after);
          final tailSources = _from(sources, after);
          final tailMobilities = _from(mobilities, after);
          points = points.sublist(0, at);
          sources = [
            for (final span in sources)
              if (span.startIndex < at) span,
          ];
          mobilities = [
            for (final span in mobilities)
              if (span.startIndex < at) span,
          ];
          for (final section in sections) {
            if (section.points.isEmpty) continue;
            // La provenance d'une portion vaut pour les segments qu'elle
            // couvre, et le premier part du point d'où elle repart.
            sources = _opened(sources, points.length, section.source);
            mobilities = _opened(mobilities, points.length, mobility);
            points = [...points, ...section.points];
          }
          // Ce qui suit le trait, décalé d'autant.
          if (tail.isNotEmpty) {
            for (final span in tailSources) {
              sources = _opened(
                sources,
                points.length + span.startIndex,
                span.value,
              );
            }
            for (final span in tailMobilities) {
              mobilities = _opened(
                mobilities,
                points.length + span.startIndex,
                span.value,
              );
            }
            points = [...points, ...tail];
          }
      }
    }

    // Invariant : des points sans portion n'existent pas (un recalage sans
    // aucune section utilisable laisse le seul point d'ouverture).
    if (points.isNotEmpty && sources.isEmpty) {
      sources = [const SketchSpan(0, GeometrySource.drawn)];
    }
    if (points.isNotEmpty && mobilities.isEmpty) {
      mobilities = [const SketchSpan(0, kDefaultMobility)];
    }
    return ResolvedSketch(
      points: points,
      sources: sources,
      mobilities: mobilities,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchHistory &&
      other.cursor == cursor &&
      sameItems(other.actions, actions);

  @override
  int get hashCode => Object.hash(cursor, Object.hashAll(actions));
}
