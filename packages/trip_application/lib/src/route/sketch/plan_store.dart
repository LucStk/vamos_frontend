import 'package:domain_core/domain_core.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/sketch/plan_history.dart';
import 'package:trip_application/src/route/sketch/plan_rub.dart';
import 'package:trip_application/src/route/sketch/sketch_action.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_write.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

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
final class PlanStore {
  const PlanStore({
    this.draft,
    this.chosen,
    this.redraw,
    this.history = PlanHistory.empty,
    this.rub,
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

  /// Le redessin en cours, null si l'on dessine un tracé neuf.
  ///
  /// Un redessin ne fait pas de tracé à lui : il remplace une portion d'une
  /// arête gardée, et c'est [Redraw] qui dit laquelle.
  final Redraw? redraw;

  /// Ce qu'Annuler et Rétablir peuvent défaire et refaire, crayon et gomme
  /// confondus.
  final PlanHistory history;

  /// Le coup de gomme en cours, ou le dernier : la carte montre ce qu'il
  /// laisse plutôt que le disque. Null hors de la gomme.
  final PlanRub? rub;

  // --- Ce que veulent dire les gestes --------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant s'il y en avait un.
  ///
  /// Sans cible : il fera son propre plan, donc repartir de la route laisse le
  /// précédent là où il est gardé.
  PlanStore startedAt(SketchAnchor anchor, {bool opensAtAnchor = false}) =>
      PlanStore(
        draft: SketchDraft(startAnchor: anchor, opensAtAnchor: opensAtAnchor),
        chosen: chosen,
        history: history,
      );

  /// Ouvre un redessin : le crayon se pose en [at], sur le premier sommet de
  /// la portion, et ce qu'on dessinera remplacera ce qui est entre les deux
  /// bornes.
  ///
  /// Le tracé qui s'ouvre n'a pas de cible : ses enregistrements passent par
  /// le redessin, qui connaît l'arête d'avant et recoud dedans.
  PlanStore redrawing(Redraw splice, {required WorldOffset at}) => PlanStore(
    draft: SketchDraft(
      startAnchor: PlanSketchAnchor(
        planId: splice.planId,
        spot: PlanVertexSpot(edgeId: splice.edge.id, vertex: splice.from),
        point: at,
      ),
    ),
    chosen: chosen,
    redraw: splice,
    history: history,
  );

  /// Le tracé devient [taken] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  ///
  /// Le crayon reprend la mobilité où ce tracé s'est arrêté : sans ça on le
  /// prolongerait dans celle du dernier tracé de la route.
  PlanStore adopted(SketchDraft taken) => PlanStore(
    draft: taken,
    chosen: taken.mobilities.lastOrNull?.value ?? chosen,
    history: history,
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
          redraw: redraw,
          history: history,
          rub: rub,
        );

  /// Oublie le tracé. La mobilité choisie reste : elle appartient au crayon,
  /// pas au tracé. L'historique aussi : il raconte les plans gardés, et eux
  /// restent.
  PlanStore cleared() => draft == null && redraw == null
      ? this
      : PlanStore(chosen: chosen, history: history, rub: rub);

  /// Retient où le pointeur a saisi le crayon, par rapport à sa pointe.
  PlanStore grabbedAt(WorldOffset pointer) =>
      _changing((d) => d.grabbedAt(pointer));

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  ///
  /// [endingAt] nul détache : le tracé ne va plus à la route, il va où le
  /// doigt est.
  PlanStore extended(WorldOffset pointer, {SketchAnchor? endingAt}) =>
      _changing(
        (d) => d.extendStroke(pointer, mobility).endingAt(endingAt),
      );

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
  PlanStore targetedAt(SketchTarget at) =>
      _changing((d) => d.targetedAt(at));

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  PlanStore failing(Failure failure) => _changing((d) => d.failing(failure));

  /// Choisit la mobilité des gestes à venir.
  PlanStore choosing(MobilityType type) => type == chosen
      ? this
      : PlanStore(
          draft: draft,
          chosen: type,
          redraw: redraw,
          history: history,
          rub: rub,
        );

  // --- Historique et gomme -------------------------------------------------

  /// Retient un geste sur les plans gardés.
  PlanStore recorded(PlanStep step) => _withHistory(history.recorded(step));

  /// Oublie ce qu'on pouvait annuler : les plans ont changé autrement que par
  /// le crayon ou la gomme, et revenir à une photo d'avant défairait ce
  /// changement sans le dire.
  PlanStore forgettingHistory() => history.canUndo || history.canRedo
      ? _withHistory(PlanHistory.empty)
      : this;

  /// Les plans viennent de revenir à une photo de [next] : le tracé en
  /// mémoire devient [resumed], et la gomme montre de nouveau le disque.
  ///
  /// Un redessin ne se reprend pas : il recoud dans l'arête telle qu'elle
  /// était quand il a commencé, et cette arête vient de changer.
  PlanStore travelled(PlanHistory next, {SketchDraft? resumed}) => PlanStore(
    draft: redraw == null ? resumed : null,
    chosen: chosen,
    history: next,
  );

  /// Le coup de gomme devient [next]. Null rend la carte au disque.
  PlanStore rubbing(PlanRub? next) => identical(next, rub)
      ? this
      : PlanStore(
          draft: draft,
          chosen: chosen,
          redraw: redraw,
          history: history,
          rub: next,
        );

  // --- Copies --------------------------------------------------------------

  PlanStore _with(SketchDraft? next) => PlanStore(
    draft: next,
    chosen: chosen,
    redraw: redraw,
    history: history,
    rub: rub,
  );

  PlanStore _withHistory(PlanHistory next) => PlanStore(
    draft: draft,
    chosen: chosen,
    redraw: redraw,
    history: next,
    rub: rub,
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

/// Ce qu'un redessin remplace : la portion qui va du sommet [from] au sommet
/// [to] de [edge], dans le plan [planId].
///
/// [edge] est l'arête telle qu'elle était quand le redessin a commencé, et
/// c'est là tout l'intérêt : chaque geste recoud dedans plutôt que dans le
/// résultat du geste précédent, donc le redessin peut s'écrire au fur et à
/// mesure sans se recouper (voir `StoredSketch.withSplicedEdge`).
final class Redraw {
  const Redraw({
    required this.planId,
    required this.edge,
    required this.from,
    required this.to,
  });

  final Id<StoredSketch> planId;
  final StoredEdge edge;
  final int from;
  final int to;
}
