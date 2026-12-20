import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/plans/plan_rub.dart';
import 'package:path_editor/src/plans/sketch_action.dart';
import 'package:path_editor/src/plans/sketch_anchor.dart';
import 'package:path_editor/src/plans/sketch_draft.dart';
import 'package:path_editor/src/plans/sketch_write.dart';
import 'package:path_editor/src/domain/mobility_type.dart';

/// L'état de l'édition d'un plan : le tracé en cours et la mobilité dans
/// laquelle on dessine, avec ce que les gestes veulent dire sur eux.
///
/// Comme `RouteStore` et `WaypointStore` : une valeur, sans Riverpod ni
/// caméra, que `PlanEditor` fait avancer et que l'application monte sur un
/// provider. Ici tout s'éprouve sans moteur ni carte.
///
/// Les plans déjà gardés ne sont pas dedans : ils vivent sur l'appareil, et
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
typedef PlanTrail = ({int count, double position, bool left});

final class PlanStore {
  const PlanStore({
    this.draft,
    this.chosen,
    this.rub,
    this.seams = const [],
    this.trail,
  });

  /// Rien en cours, aucune mobilité choisie.
  static const idle = PlanStore();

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
  final PlanTrail? trail;

  /// Le coup de gomme en cours, ou le dernier : la carte montre ce qu'il
  /// laisse plutôt que le disque. Null hors de la gomme.
  final PlanRub? rub;

  /// Les segments droits que le dernier coup de gomme a laissés en recousant
  /// les trous : la baguette peut les recaler sur les voies. Vide dès que les
  /// plans changent par un autre geste.
  final List<RubSeam> seams;

  // --- Ce que veulent dire les gestes --------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant s'il y en avait un.
  ///
  /// Sans cible : il fera son propre plan, donc repartir de la route laisse le
  /// précédent là où il est gardé.
  PlanStore startedAt(SketchAnchor anchor, {bool opensAtAnchor = false}) =>
      PlanStore(
        draft: SketchDraft(startAnchor: anchor, opensAtAnchor: opensAtAnchor),
        chosen: chosen,
      );

  /// Le tracé devient [taken] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  ///
  /// Le crayon reprend la mobilité où ce tracé s'est arrêté : sans ça on le
  /// prolongerait dans celle du dernier tracé de la route.
  PlanStore adopted(SketchDraft taken) => PlanStore(
    draft: taken,
    chosen: taken.mobilities.lastOrNull?.value ?? chosen,
  );

  /// Sème [type] comme mobilité du crayon, à défaut de choix.
  ///
  /// L'ouverture du voyage y met celle de son dernier tracé : le crayon part
  /// dans la mobilité où la route s'est arrêtée. Cette branche repasse à
  /// chaque retour à la lecture, sortie d'outil comprise, donc elle ne doit
  /// pas effacer un choix fait entre-temps.
  PlanStore seeded(MobilityType? type) => chosen != null || type == null
      ? this
      : PlanStore(
          draft: draft,
          chosen: type,
          rub: rub,
          seams: seams,
          trail: trail,
        );

  /// Oublie le tracé. La mobilité choisie reste : elle appartient au crayon,
  /// pas au tracé. L'historique aussi : il raconte les plans gardés, et eux
  /// restent.
  PlanStore cleared() =>
      draft == null ? this : PlanStore(chosen: chosen, rub: rub, seams: seams);

  /// Le tracé vient de s'ouvrir sur une arête gardée, en [position] sur elle.
  PlanStore leavingFrom(double position) =>
      _withTrail((count: 0, position: position, left: false));

  /// Le doigt parti d'une arête gardée est encore sur elle, en [position].
  PlanStore alongTrail(double position) => switch (trail) {
    (:final count, left: false, position: _) => _withTrail((
      count: count + 1,
      position: position,
      left: false,
    )),
    _ => this,
  };

  /// Le doigt parti d'une arête gardée l'a quittée.
  PlanStore offTrail() => switch (trail) {
    (:final count, :final position, left: false) => _withTrail((
      count: count,
      position: position,
      left: true,
    )),
    _ => this,
  };

  /// Le trait n'est plus suivi sur son arête.
  PlanStore withoutTrail() => trail == null ? this : _withTrail(null);

  /// Retient où le pointeur a saisi le crayon, par rapport à sa pointe.
  PlanStore grabbedAt(WorldOffset pointer) =>
      _changing((d) => d.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  ///
  /// [endingAt] nul détache : le tracé ne va plus à la route, il va où le
  /// doigt est.
  PlanStore extended(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _changing((d) => d.extendStroke(pointer, mobility).endingAt(endingAt));

  /// Le doigt se lève : le geste devient une action, annulable d'un seul undo.
  PlanStore released() => _changing((d) => d.endStroke());

  /// Ajoute des points comme un geste déjà achevé (un point posé, le curseur).
  PlanStore appended(List<WorldOffset> points) =>
      _changing((d) => d.appending(points, mobility));

  /// Efface les [count] derniers points.
  PlanStore erased(int count) => _changing((d) => d.erase(count));

  /// Remplace la portion en cours par le tracé recalé sur les voies.
  PlanStore snapped(List<SketchSection> sections) =>
      _changing((d) => d.snapped(sections));

  /// Détache l'arrivée du tracé de la route.
  PlanStore detached() => _changing((d) => d.detached());

  /// Dit où le tracé est désormais gardé. Vient de l'écriture, qui seule
  /// choisit l'arête d'un tracé qui vient de naître.
  PlanStore targetedAt(SketchTarget at) => _changing((d) => d.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  PlanStore failing(Failure failure) => _changing((d) => d.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  PlanStore choosing(MobilityType type) => type == chosen
      ? this
      : PlanStore(
          draft: draft,
          chosen: type,
          rub: rub,
          seams: seams,
          trail: trail,
        );

  // --- Historique et gomme -------------------------------------------------

  /// Les plans viennent de revenir à une photo de l'historique : le tracé en
  /// mémoire devient [resumed], et la gomme montre de nouveau le disque.
  PlanStore resumed(SketchDraft? resumed) =>
      PlanStore(draft: resumed, chosen: chosen);

  /// Le coup de gomme devient [next]. Null rend la carte au disque.
  PlanStore rubbing(PlanRub? next) => identical(next, rub)
      ? this
      : PlanStore(
          draft: draft,
          chosen: chosen,
          rub: next,
          seams: seams,
          trail: trail,
        );

  /// Retient les segments recousus par le dernier coup de gomme.
  PlanStore withSeams(List<RubSeam> next) => PlanStore(
    draft: draft,
    chosen: chosen,
    rub: rub,
    seams: next,
    trail: trail,
  );

  // --- Copies --------------------------------------------------------------

  PlanStore _with(SketchDraft? next) => PlanStore(
    draft: next,
    chosen: chosen,
    rub: rub,
    seams: seams,
    trail: trail,
  );

  PlanStore _withTrail(PlanTrail? next) => PlanStore(
    draft: draft,
    chosen: chosen,
    rub: rub,
    seams: seams,
    trail: next,
  );

  /// Applique [change] au tracé en cours. Sans tracé, ou si l'action ne change
  /// rien — un undo sans rien à annuler —, rend `this` : l'appelant y lit qu'il
  /// n'a rien à écrire.
  PlanStore _changing(SketchDraft Function(SketchDraft draft) change) {
    final current = draft;
    if (current == null) return this;
    final next = change(current);
    return next == current ? this : _with(next);
  }
}
