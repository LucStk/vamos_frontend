import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/sketch_action.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_history.dart';
import 'package:trip_application/src/route/sketch/sketch_write.dart';

/// Tracé en cours de saisie, destiné à un calque.
///
/// Seul détenteur de l'état d'édition : les actions de l'utilisateur
/// ([history]), le geste en cours ([stroke]), les points qui en résultent
/// ([points]) et la provenance de chaque portion ([sources]).
///
/// [points] n'est jamais posé de l'extérieur : il est rejoué depuis
/// [history] à chaque mutation, donc il ne peut pas raconter autre chose que
/// l'historique. C'est la raison pour laquelle cette classe est écrite à la
/// main plutôt qu'avec `freezed` : un `copyWith` généré rouvrirait la porte à
/// un appelant qui pose les points lui-même.
final class SketchDraft {
  SketchDraft._({
    required this.startAnchor,
    required this.endAnchor,
    required this.target,
    required this.opensAtAnchor,
    required this.history,
    required ResolvedSketch base,
    required ResolvedSketch resolved,
    required this.stroke,
    required this.strokeMobility,
    required this.grabOffset,
    required this.lastFailure,
  }) : _base = base,
       _resolved = resolved;

  /// Nouveau tracé ancré à [startAnchor], rien de dessiné.
  ///
  /// [opensAtAnchor] : l'ancre ouvre le tracé et compte parmi ses points.
  /// C'est le cas de l'origine d'un voyage sans route ; elle seule ne fait pas
  /// un segment (voir [hasSegment]).
  factory SketchDraft({
    required SketchAnchor startAnchor,
    bool opensAtAnchor = false,
  }) {
    // Le point d'ouverture fait la base : l'historique ne le raconte pas, donc
    // tout effacer ne doit pas le perdre.
    //
    // Sans piste de mobilité, et c'est voulu : ce point appartient au premier
    // geste, donc c'est la mobilité de ce geste qui couvre l'indice 0. Lui en
    // semer une ici ouvrirait une portion fantôme d'un seul segment, qui se
    // verrait — l'origine d'un voyage serait reliée à pied à un tracé fait à
    // vélo.
    final base = opensAtAnchor
        ? ResolvedSketch(
            points: [startAnchor.point],
            sources: const [SketchSpan(0, GeometrySource.drawn)],
            mobilities: const [],
          )
        : ResolvedSketch.empty;
    return SketchDraft._(
      startAnchor: startAnchor,
      endAnchor: null,
      // Un tracé qui naît n'est gardé nulle part : son premier enregistrement
      // lui donnera une arête, et c'est ainsi qu'il ne remplace pas celle d'un
      // autre.
      target: null,
      opensAtAnchor: opensAtAnchor,
      history: SketchHistory.empty,
      base: base,
      resolved: base,
      stroke: const [],
      strokeMobility: null,
      grabOffset: Offset.zero,
      lastFailure: null,
    );
  }

  /// Tracé rechargé depuis le disque : ses points et ses deux pistes sont
  /// donnés, pas rejoués.
  ///
  /// Ils deviennent la base du tracé — ce dont l'historique part sans le
  /// raconter. Les gestes suivants s'ajoutent par-dessus, et peuvent mordre
  /// dedans : effacer y revient, annuler la rend telle quelle.
  ///
  /// L'historique repart vide, donc on n'annule pas au-delà d'un rechargement.
  /// C'est voulu : personne n'attend que son undo survive à une fermeture de
  /// l'application, et le journal d'actions n'a pas à être versionné pour
  /// toujours. Seul l'état résolu est durable.
  factory SketchDraft.restored({
    required SketchAnchor startAnchor,
    required List<WorldOffset> points,
    required List<SketchSpan<GeometrySource>> sources,
    required List<SketchSpan<MobilityType>> mobilities,
    SketchAnchor? endAnchor,
    bool opensAtAnchor = false,
    required SketchTarget target,
  }) {
    final base = ResolvedSketch(
      points: points,
      sources: sources,
      mobilities: mobilities,
    );
    return SketchDraft._(
      startAnchor: startAnchor,
      endAnchor: endAnchor,
      target: target,
      opensAtAnchor: opensAtAnchor,
      history: SketchHistory.empty,
      base: base,
      resolved: base,
      stroke: const [],
      strokeMobility: null,
      grabOffset: Offset.zero,
      lastFailure: null,
    );
  }

  /// Ancre de départ : d'où le tracé part sur la route existante.
  final SketchAnchor startAnchor;

  /// Ancre d'arrivée, si le tracé est venu se raccrocher à la route.
  final SketchAnchor? endAnchor;

  /// L'arête où ce tracé est gardé, null tant qu'il ne l'est pas.
  ///
  /// C'est l'identité de la session d'édition : sans elle, deux tracés se
  /// partageraient un enregistrement, et un tracé repris se ferait remplacer
  /// par le suivant.
  final SketchTarget? target;

  /// [startAnchor] fait partie des points du tracé.
  final bool opensAtAnchor;

  final SketchHistory history;

  /// Points du geste en cours, pas encore empilés dans [history] : un drag
  /// forme une seule action, clôturée par [endStroke].
  final List<WorldOffset> stroke;

  /// La mobilité du geste en cours. Lue au premier point et gardée jusqu'au
  /// bout : changer de mobilité au milieu d'un trait ne coupe pas le trait.
  /// Sans objet quand [stroke] est vide.
  final MobilityType? strokeMobility;

  /// Position du pointeur relativement à la pointe du crayon, au moment de la
  /// saisie.
  final Offset grabOffset;

  /// Échec de la dernière demande portant sur ce tracé (validation,
  /// prévisualisation), à afficher dans le panneau. Toute modification du
  /// tracé l'efface : l'échec parlait du tracé tel qu'il était.
  final Failure? lastFailure;

  /// Le tracé dont l'historique part sans le raconter : ce qui a été rechargé
  /// du disque, ou le seul point d'ouverture pour un tracé neuf. Vide le plus
  /// souvent.
  final ResolvedSketch _base;

  /// L'historique rejoué par-dessus [_base]. Le geste en cours n'y est pas.
  final ResolvedSketch _resolved;

  /// Points du tracé, dans l'ordre : l'historique rejoué, puis le geste en
  /// cours s'il y en a un.
  late final List<WorldOffset> points = stroke.isEmpty
      ? _resolved.points
      : [..._resolved.points, ...stroke];

  /// Les deux pistes, geste en cours compris : il est dessiné à main levée,
  /// dans [strokeMobility].
  late final ResolvedSketch _live = stroke.isEmpty
      ? _resolved
      : _resolved.opening(
          GeometrySource.drawn,
          strokeMobility ?? kDefaultMobility,
        );

  /// D'où vient la géométrie de chaque portion de [points].
  List<SketchSpan<GeometrySource>> get sources => _live.sources;

  /// Dans quelle mobilité chaque portion de [points] a été dessinée.
  List<SketchSpan<MobilityType>> get mobilities => _live.mobilities;

  /// Où commence la dernière portion : le premier point dessiné dans sa
  /// mobilité.
  int get _lastRunStart => mobilities.isEmpty ? 0 : mobilities.last.startIndex;

  /// La dernière portion du tracé : celle qu'un recalage peut suivre.
  ///
  /// Un recalage suit un seul réseau — routes, voies ferrées, lignes de ferry
  /// — donc il ne peut porter que sur une portion dessinée dans une seule
  /// mobilité. C'est la dernière, celle qu'on vient de dessiner.
  ///
  /// [from] est le point d'où elle part : la fin de la portion précédente, ou
  /// l'ancre de départ pour la première. Le recalage en a besoin pour ne pas
  /// décoller de ce qui précède. Null quand l'ancre ouvre le tracé : elle est
  /// déjà le premier des [points] rendus ici.
  ({WorldOffset? from, List<WorldOffset> points, MobilityType mobility})
  get lastRun {
    final all = points;
    final at = _lastRunStart;
    return (
      from: at > 0
          ? all[at - 1]
          : (opensAtAnchor ? null : startAnchor.point),
      points: at == 0 ? all : all.sublist(at),
      mobility: mobilities.isEmpty ? kDefaultMobility : mobilities.last.value,
    );
  }

  /// La dernière action est un recalage : la dernière portion suit déjà les
  /// voies, il n'y a plus rien à proposer de la recaler.
  bool get lastRunSnapped =>
      history.cursor > 0 && history.actions[history.cursor - 1] is SnapAction;

  /// Le point qui ouvre le tracé, s'il y en a un.
  WorldOffset? get _startPoint => opensAtAnchor ? startAnchor.point : null;

  /// Dernier point effectivement dessiné.
  WorldOffset? get last => points.isEmpty ? null : points.last;

  /// Pointe du crayon : dernier point dessiné, ou l'ancre de départ.
  WorldOffset get tip => last ?? startAnchor.point;

  /// Le tracé contient au moins un segment à envoyer. Partir de l'origine
  /// d'un voyage sans route met l'origine elle-même dans [points] : seule,
  /// elle ne fait pas un segment.
  bool get hasSegment => switch (points.length) {
    0 => false,
    1 => !opensAtAnchor,
    _ => true,
  };

  /// Le tracé part d'un autre tracé : c'est une branche.
  ///
  /// Le voyage n'a rien où l'accrocher tant que son hôte n'est pas devenu de
  /// la route : elle se garde sur l'appareil, mais ne s'ajoute pas.
  bool get isBranch => startAnchor is PlanSketchAnchor;

  bool get canUndo => history.canUndo;
  bool get canRedo => history.canRedo;

  // --- Mutations -----------------------------------------------------------

  /// Mémorise la position du pointeur relativement à la pointe du crayon.
  SketchDraft grabbedAt(WorldOffset pointer) =>
      _copy(grabOffset: pointer.value - tip.value);

  /// Ajoute un point au geste en cours, en tenant compte du décalage de saisie.
  ///
  /// [mobility] n'est retenue qu'au premier point : le trait entier appartient
  /// à la mobilité dans laquelle il a commencé.
  SketchDraft extendStroke(WorldOffset pointer, MobilityType mobility) => _copy(
    stroke: [...stroke, WorldOffset(pointer.value - grabOffset)],
    strokeMobility: stroke.isEmpty ? mobility : strokeMobility,
  );

  /// Clôt le geste en cours : il devient une action de l'historique, donc
  /// annulable d'un seul undo.
  SketchDraft endStroke() => stroke.isEmpty
      ? this
      : _replaying(
          history.push(
            AppendAction(stroke, strokeMobility ?? kDefaultMobility),
          ),
          stroke: const [],
        );

  /// Ajoute des points, comme un geste déjà achevé (un point posé, le curseur).
  SketchDraft appending(List<WorldOffset> added, MobilityType mobility) =>
      added.isEmpty
      ? this
      : _replaying(history.push(AppendAction(added, mobility)));

  /// Efface les [count] derniers points.
  ///
  /// Jamais le point d'ouverture : il n'est pas dessiné, c'est l'origine du
  /// voyage. Quand il ne reste que lui, il n'y a plus rien à effacer.
  SketchDraft erase(int count) =>
      count <= 0 || points.length <= (_startPoint == null ? 0 : 1)
      ? this
      : _replaying(history.push(EraseAction(count)));

  /// Remplace la dernière portion ([lastRun]) par le tracé recalé sur les
  /// voies, découpé selon ce que le recalage a trouvé. Ce qui précède ne
  /// change pas, et le point d'ouverture est conservé.
  ///
  /// Rien à recaler, rien à faire : sans quoi accepter un recalage vide
  /// effacerait la portion.
  SketchDraft snapped(List<SketchSection> sections) => sections.isEmpty
      ? this
      : _replaying(history.push(SnapAction(sections)));

  /// Annule la dernière action.
  SketchDraft undo() => canUndo ? _replaying(history.undo()) : this;

  /// Rétablit la dernière action annulée.
  SketchDraft redo() => canRedo ? _replaying(history.redo()) : this;

  /// Rattache l'arrivée du tracé à une ancre, ou la détache si [hit] est nul.
  /// Le tracé sait désormais où il est gardé. Dit par l'enregistrement, qui
  /// seul choisit l'arête d'un tracé qui vient de naître.
  SketchDraft targetedAt(SketchTarget at) =>
      at == target ? this : _copy(target: at);

  SketchDraft endingAt(SketchAnchor? hit) =>
      hit == null ? _copy(detach: true) : _copy(endAnchor: hit);

  /// Détache l'arrivée du tracé de la route.
  SketchDraft detached() => endingAt(null);

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  SketchDraft failing(Failure failure) => _copy(failure: failure);

  // --- Copies --------------------------------------------------------------

  /// Copie avec un historique changé : les points et leur provenance sont
  /// rejoués ici, et nulle part ailleurs.
  SketchDraft _replaying(SketchHistory next, {List<WorldOffset>? stroke}) =>
      _copy(
        history: next,
        resolved: next.resolve(startPoint: _startPoint, base: _base),
        stroke: stroke,
      );

  /// Toute copie efface [lastFailure] : seul [failing] le pose.
  SketchDraft _copy({
    SketchHistory? history,
    ResolvedSketch? resolved,
    List<WorldOffset>? stroke,
    MobilityType? strokeMobility,
    Offset? grabOffset,
    SketchAnchor? endAnchor,
    SketchTarget? target,
    bool detach = false,
    Failure? failure,
  }) => SketchDraft._(
    startAnchor: startAnchor,
    endAnchor: detach ? null : (endAnchor ?? this.endAnchor),
    target: target ?? this.target,
    opensAtAnchor: opensAtAnchor,
    history: history ?? this.history,
    base: _base,
    resolved: resolved ?? _resolved,
    stroke: stroke ?? this.stroke,
    // Sans objet une fois le geste clos : inutile de la remettre à null,
    // personne ne la lit alors.
    strokeMobility: strokeMobility ?? this.strokeMobility,
    grabOffset: grabOffset ?? this.grabOffset,
    lastFailure: failure,
  );

  // Comparé sur ce qui est stocké : [points] et [sources] en découlent — mais
  // seulement à base égale, puisque l'historique ne la raconte pas.
  @override
  bool operator ==(Object other) =>
      other is SketchDraft &&
      sameItems(other._base.points, _base.points) &&
      other.startAnchor == startAnchor &&
      other.endAnchor == endAnchor &&
      other.target == target &&
      other.opensAtAnchor == opensAtAnchor &&
      other.grabOffset == grabOffset &&
      other.lastFailure == lastFailure &&
      other.history == history &&
      sameItems(other.stroke, stroke);

  @override
  int get hashCode => Object.hash(
    startAnchor,
    endAnchor,
    target,
    opensAtAnchor,
    grabOffset,
    lastFailure,
    history,
    Object.hashAll(stroke),
    Object.hashAll(_base.points),
  );
}
