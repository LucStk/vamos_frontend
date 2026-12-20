import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/bridge/draft_write.dart';
import 'package:path_editor/src/draft/draft_step.dart';
import 'package:path_editor/src/draft/sketch_anchor.dart';
import 'package:path_editor/src/draft/sketch_draft.dart';
import 'package:path_editor/src/eraser/sketch_rub.dart';
import 'package:path_editor/src/model/mobility_type.dart';

/// L'état de l'édition d'un tracé : le tracé en cours et la mobilité dans
/// laquelle on dessine, avec ce que les gestes veulent dire sur eux.
///
/// Comme `RouteStore` et `WaypointStore` : une valeur, sans Riverpod ni
/// caméra, que `SketchEditor` fait avancer et que l'application monte sur un
/// provider. Ici tout s'éprouve sans moteur ni carte.
///
/// Les tracés déjà gardés ne sont pas dedans : ils vivent sur l'appareil, et
/// l'éditeur les lit par son dépôt.
///
/// Chaque intention rend l'état d'après. Celles qui demandent un tracé se
/// rendent telles quelles quand il n'y en a pas : un geste qui arrive sans
/// tracé ne fabrique pas de tracé par surprise — seul [startedAt] en ouvre un.
///
/// Pas d'égalité de valeur, volontairement. Un trait pose un point par image,
/// et chaque comparaison parcourrait toute sa liste de points ; l'identité
/// suffit, puisqu'une intention qui ne change rien rend déjà `this`.
/// Le trait en cours, s'il est parti d'une arête gardée : combien de ses
/// premiers points sont restés posés sur elle, où sur elle était le dernier,
/// et si le doigt l'a quittée depuis.
typedef SketchTrail = ({int count, double position, bool left});

final class SketchEditorState {
  const SketchEditorState({
    this.draft,
    this.chosen,
    this.rub,
    this.seams = const [],
    this.trail,
  });

  /// Rien en cours, aucune mobilité choisie.
  static const idle = SketchEditorState();

  /// Le tracé en cours, null s'il n'y en a pas.
  final SketchDraft? draft;

  /// La mobilité choisie, null si personne ne l'a encore choisie. Voir
  /// [seeded] : l'ouverture du voyage sème celle du dernier tracé de la route,
  /// mais ne remplace pas un choix.
  final MobilityType? chosen;

  /// La mobilité des gestes à venir. Ce qui est déjà tracé garde la sienne :
  /// en changer ouvre une portion, ça ne repeint pas le tracé.
  MobilityType get mobility => chosen ?? kDefaultMobility;

  /// Il y a de quoi écrire : un tracé, et au moins un segment dedans.
  bool get hasSegment => draft?.hasSegment ?? false;

  /// La mobilité que suit le recalage : celle de la portion en cours, ou celle
  /// du crayon tant que rien n'est dessiné.
  MobilityType get matchMobility {
    final current = draft;
    return current == null || current.points.isEmpty
        ? mobility
        : current.lastRun.mobility;
  }

  /// Où ce tracé est gardé, null tant qu'il ne l'est pas.
  SketchTarget? get target => draft?.target;

  /// Le trait en cours, s'il est parti d'une arête gardée ; null pour tout
  /// autre trait. Il dit au lever du doigt si le trait redessine l'arête ou y
  /// greffe une branche. Un tracé ouvert, repris ou oublié l'efface.
  final SketchTrail? trail;

  /// Le coup de gomme en cours, ou le dernier : la carte montre ce qu'il
  /// laisse plutôt que le disque. Null hors de la gomme.
  final SketchRub? rub;

  /// Les segments droits que le dernier coup de gomme a laissés en recousant
  /// les trous : la baguette peut les recaler sur les voies. Vide dès que les
  /// tracés changent par un autre geste.
  final List<RubSeam> seams;

  // --- Ce que veulent dire les gestes --------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant s'il y en avait un.
  ///
  /// Sans cible : il fera son propre tracé, donc repartir de la route laisse le
  /// précédent là où il est gardé.
  SketchEditorState startedAt(
    SketchAnchor anchor, {
    bool opensAtAnchor = false,
  }) => SketchEditorState(
    draft: SketchDraft(startAnchor: anchor, opensAtAnchor: opensAtAnchor),
    chosen: chosen,
  );

  /// Le tracé devient [taken] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  ///
  /// Le crayon reprend la mobilité où ce tracé s'est arrêté : sans ça on le
  /// prolongerait dans celle du dernier tracé de la route.
  SketchEditorState adopted(SketchDraft taken) => SketchEditorState(
    draft: taken,
    chosen: taken.mobilities.lastOrNull?.value ?? chosen,
  );

  /// Sème [type] comme mobilité du crayon, à défaut de choix.
  ///
  /// L'ouverture du voyage y met celle de son dernier tracé : le crayon part
  /// dans la mobilité où la route s'est arrêtée. Cette branche repasse à
  /// chaque retour à la lecture, sortie d'outil comprise, donc elle ne doit
  /// pas effacer un choix fait entre-temps.
  SketchEditorState seeded(MobilityType? type) => chosen != null || type == null
      ? this
      : SketchEditorState(
          draft: draft,
          chosen: type,
          rub: rub,
          seams: seams,
          trail: trail,
        );

  /// Oublie le tracé. La mobilité choisie reste : elle appartient au crayon,
  /// pas au tracé. L'historique aussi : il raconte les tracés gardés, et eux
  /// restent.
  SketchEditorState cleared() => draft == null
      ? this
      : SketchEditorState(chosen: chosen, rub: rub, seams: seams);

  /// Le tracé vient de s'ouvrir sur une arête gardée, en [position] sur elle.
  SketchEditorState leavingFrom(double position) =>
      _withTrail((count: 0, position: position, left: false));

  /// Le doigt parti d'une arête gardée est encore sur elle, en [position].
  SketchEditorState alongTrail(double position) => switch (trail) {
    (:final count, left: false, position: _) => _withTrail((
      count: count + 1,
      position: position,
      left: false,
    )),
    _ => this,
  };

  /// Le doigt parti d'une arête gardée l'a quittée.
  SketchEditorState offTrail() => switch (trail) {
    (:final count, :final position, left: false) => _withTrail((
      count: count,
      position: position,
      left: true,
    )),
    _ => this,
  };

  /// Le trait n'est plus suivi sur son arête.
  SketchEditorState withoutTrail() => trail == null ? this : _withTrail(null);

  /// Retient où le pointeur a saisi le crayon, par rapport à sa pointe.
  SketchEditorState grabbedAt(WorldOffset pointer) =>
      _changing((d) => d.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  ///
  /// [endingAt] nul détache : le tracé ne va plus à la route, il va où le
  /// doigt est.
  SketchEditorState extended(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _changing((d) => d.extendStroke(pointer, mobility).endingAt(endingAt));

  /// Le doigt se lève : le geste devient une action, annulable d'un seul undo.
  SketchEditorState released() => _changing((d) => d.endStroke());

  /// Ajoute des points comme un geste déjà achevé (un point posé, le curseur).
  SketchEditorState appended(List<WorldOffset> points) =>
      _changing((d) => d.appending(points, mobility));

  /// Efface les [count] derniers points.
  SketchEditorState erased(int count) => _changing((d) => d.erase(count));

  /// Remplace la portion en cours par le tracé recalé sur les voies.
  SketchEditorState snapped(List<SketchSection> sections) =>
      _changing((d) => d.snapped(sections));

  /// Détache l'arrivée du tracé de la route.
  SketchEditorState detached() => _changing((d) => d.detached());

  /// Dit où le tracé est désormais gardé. Vient de l'écriture, qui seule
  /// choisit l'arête d'un tracé qui vient de naître.
  SketchEditorState targetedAt(SketchTarget at) =>
      _changing((d) => d.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  SketchEditorState failing(Failure failure) =>
      _changing((d) => d.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  SketchEditorState choosing(MobilityType type) => type == chosen
      ? this
      : SketchEditorState(
          draft: draft,
          chosen: type,
          rub: rub,
          seams: seams,
          trail: trail,
        );

  // --- Historique et gomme -------------------------------------------------

  /// Les tracés viennent de revenir à une photo de l'historique : le tracé en
  /// mémoire devient [resumed], et la gomme montre de nouveau le disque.
  SketchEditorState resumed(SketchDraft? resumed) =>
      SketchEditorState(draft: resumed, chosen: chosen);

  /// Le coup de gomme devient [next]. Null rend la carte au disque.
  SketchEditorState rubbing(SketchRub? next) => identical(next, rub)
      ? this
      : SketchEditorState(
          draft: draft,
          chosen: chosen,
          rub: next,
          seams: seams,
          trail: trail,
        );

  /// Retient les segments recousus par le dernier coup de gomme.
  SketchEditorState withSeams(List<RubSeam> next) => SketchEditorState(
    draft: draft,
    chosen: chosen,
    rub: rub,
    seams: next,
    trail: trail,
  );

  // --- Copies --------------------------------------------------------------

  SketchEditorState _with(SketchDraft? next) => SketchEditorState(
    draft: next,
    chosen: chosen,
    rub: rub,
    seams: seams,
    trail: trail,
  );

  SketchEditorState _withTrail(SketchTrail? next) => SketchEditorState(
    draft: draft,
    chosen: chosen,
    rub: rub,
    seams: seams,
    trail: next,
  );

  /// Applique [change] au tracé en cours. Sans tracé, ou si l'action ne change
  /// rien — un undo sans rien à annuler —, rend `this` : l'appelant y lit qu'il
  /// n'a rien à écrire.
  SketchEditorState _changing(SketchDraft Function(SketchDraft draft) change) {
    final current = draft;
    if (current == null) return this;
    final next = change(current);
    return next == current ? this : _with(next);
  }
}
