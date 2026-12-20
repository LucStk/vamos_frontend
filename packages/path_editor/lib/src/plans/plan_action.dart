part of 'plan_editor.dart';

/// Ce qu'un geste ou une commande veut dire pour les plans : l'entrée de la
/// machine de [PlanEditor].
///
/// Une action ne fait rien. Elle décrit une intention ; [planTransition] en
/// tire l'état d'après et les écritures à lancer, et [PlanEditor.dispatch]
/// les exécute. Les modes de la carte n'envoient que ça : tout ce qui demande
/// de connaître le tracé se décide dans la transition.
///
/// Les constructeurs nommés portent le nom de l'intention, pour s'écrire en
/// raccourci là où une action est attendue : `editor.dispatch(.grab(p))`.
sealed class PlanAction {
  const PlanAction();

  // --- Le crayon -----------------------------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  const factory PlanAction.start(SketchAnchor anchor, {bool opensAtAnchor}) =
      PlanStart;

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  const factory PlanAction.adopt(SketchDraft draft) = PlanAdopt;

  /// Oublie le tracé, sur l'appareil comme en mémoire, et l'historique avec.
  /// On efface aussi quand le tracé vient de devenir de la route, et revenir
  /// à une photo d'avant le doublerait.
  const factory PlanAction.clear() = PlanClear;

  /// Le doigt se lève : le geste devient une action annulable, et ce qui est
  /// tracé mérite le disque. Parti d'une arête gardée, le trait y greffe une
  /// branche, à l'endroit où le doigt l'a quittée.
  const factory PlanAction.release() = PlanRelease;

  /// Reprend l'arête gardée [edgeId] là où elle s'arrête : le crayon s'y
  /// pose, et le trait qui suit la prolonge.
  const factory PlanAction.continuePlan({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
  }) = PlanContinue;

  /// Retient où le pointeur a saisi le crayon.
  const factory PlanAction.grab(WorldOffset pointer) = PlanGrab;

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  const factory PlanAction.extend(
    WorldOffset pointer, {
    SketchAnchor? endingAt,
  }) = PlanExtend;

  /// Efface les [count] derniers points du tracé.
  const factory PlanAction.erase(int count) = PlanErase;

  /// Remplace la portion en cours par le tracé recalé sur les voies.
  const factory PlanAction.snap(List<SketchSection> sections) = PlanSnap;

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  const factory PlanAction.fail(Failure failure) = PlanFail;

  /// Choisit la mobilité des gestes à venir. Un calque n'a qu'une mobilité :
  /// en changer au milieu d'un tracé déjà gardé le ferme, et la suite part
  /// dans un calque neuf, accroché à son bout.
  const factory PlanAction.chooseMobility(MobilityType type) =
      PlanChooseMobility;

  /// Sème [type] comme mobilité du crayon, à défaut de choix déjà fait.
  const factory PlanAction.seedMobility(MobilityType? type) = PlanSeedMobility;

  /// Laisse le tracé sur l'appareil et le retire de la mémoire : on quitte
  /// l'outil, la carte le reprendra de là.
  const factory PlanAction.forgetInMemory() = PlanForgetInMemory;

  // --- Repasser sur un tracé gardé -----------------------------------------

  /// Ouvre un tracé sur l'arête gardée [edgeId], au sommet le plus proche de
  /// [position] : le trait qui suit la redessine s'il se lève sur elle
  /// ([releaseOn]), et y greffe une branche sinon ([release]).
  const factory PlanAction.startOnPlan({
    required Id<StoredSketch> planId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) = PlanStartOn;

  /// Le doigt parti d'une arête gardée est sur elle : en [position] sur sa
  /// polyligne, en [pointer] sur la carte.
  const factory PlanAction.alongPlan(
    WorldOffset pointer, {
    required double position,
  }) = PlanAlong;

  /// Le doigt parti d'une arête gardée l'a quittée : le trait va où il est.
  const factory PlanAction.offPlan(WorldOffset pointer) = PlanOff;

  /// Le doigt se lève sur l'arête gardée [edgeId], en [position] sur elle.
  /// Un trait parti de cette même arête redessine la portion qui va de son
  /// départ jusqu'ici ; tout autre trait se lève comme d'habitude.
  const factory PlanAction.releaseOn(
    Id<StoredEdge> edgeId,
    double position, {
    Id<StoredSketch>? planId,
  }) = PlanReleaseOn;

  // --- Les lignes ----------------------------------------------------------

  /// Tire une ligne droite, ou une multiligne : un calque neuf, qui part de
  /// [from] puis passe par [joints], et s'arrête en [end] s'il est donné.
  const factory PlanAction.drawLine({
    required WorldOffset from,
    required List<WorldOffset> joints,
    WorldOffset? end,
  }) = PlanDrawLine;

  /// Fait de [a] et [b] le calque ligne [id], dans la mobilité du crayon.
  const factory PlanAction.startLine(
    Id<StoredSketch> id,
    WorldOffset a,
    WorldOffset b,
  ) = PlanStartLine;

  /// Déplace le point [index] de la ligne [id] en [point].
  const factory PlanAction.moveLinePoint(
    Id<StoredSketch> id,
    int index,
    WorldOffset point,
  ) = PlanMoveLinePoint;

  /// Ajoute un point en [point] à la ligne [id] : il devient son point
  /// [index].
  const factory PlanAction.insertLinePoint(
    Id<StoredSketch> id,
    int index,
    WorldOffset point,
  ) = PlanInsertLinePoint;

  /// Retire le point [index] de la ligne [id]. Avec moins de deux points, ce
  /// n'est plus une ligne : le calque disparaît.
  const factory PlanAction.removeLinePoint(Id<StoredSketch> id, int index) =
      PlanRemoveLinePoint;

  /// Le bout [index] de la ligne [id] est lâché sur le bout [ontoIndex] de la
  /// ligne [onto]. De même mobilité, elles n'en font plus qu'une ; sinon le
  /// bout se pose seulement sur l'autre.
  const factory PlanAction.joinLines(
    Id<StoredSketch> id,
    int index,
    Id<StoredSketch> onto,
    int ontoIndex,
  ) = PlanJoinLines;

  // --- Les calques ---------------------------------------------------------

  /// Supprime le calque [planId] en entier.
  factory PlanAction.dropPlan(Id<StoredSketch> planId) => PlanDrop([planId]);

  /// Supprime les calques [planIds] en entier, en un seul pas. [along] : ce
  /// que la même suppression a changé aux calques, rangé dans ce pas.
  const factory PlanAction.dropPlans(
    List<Id<StoredSketch>> planIds, {
    LayerChange? along,
  }) = PlanDrop;

  /// Fond les calques [planIds] en un seul, le premier. Refusée si l'un ne
  /// touche pas les autres bout à bout, ou n'a pas leur mobilité.
  const factory PlanAction.mergeAll(List<Id<StoredSketch>> planIds) =
      PlanMergeAll;

  /// Fond le calque [source] dans [target]. Refusée s'ils ne se touchent pas
  /// bout à bout ou n'ont pas la même mobilité.
  const factory PlanAction.mergeInto(
    Id<StoredSketch> source,
    Id<StoredSketch> target,
  ) = PlanMergeInto;

  /// La route a avancé sur un plan, ou reculé dans un : le serveur a écrit
  /// les plans avec elle, ceux d'ici sont à relire.
  const factory PlanAction.routeMovedPlans() = PlanRouteMoved;

  // --- La gomme ------------------------------------------------------------

  /// Le doigt de la gomme passe par [points] : ce qui est à moins de [radius]
  /// de son chemin s'efface, à l'écran seulement.
  const factory PlanAction.rubThrough(
    List<WorldOffset> points, {
    required double radius,
  }) = PlanRubThrough;

  /// Le doigt de la gomme se lève : ce qu'il a effacé va sur l'appareil.
  const factory PlanAction.endRub() = PlanEndRub;

  /// Le système a repris le doigt : rien de ce coup de gomme ne reste.
  const factory PlanAction.cancelRub() = PlanCancelRub;

  /// On quitte la gomme : la carte montre de nouveau le disque.
  const factory PlanAction.forgetRub() = PlanForgetRub;

  /// Remplace des segments laissés par la gomme par leur recalage sur les
  /// voies : [matched] donne, pour chacun, les points à poser entre ses
  /// deux bouts.
  const factory PlanAction.snapSeams(List<(RubSeam, List<LatLng>)> matched) =
      PlanSnapSeams;

  // --- Ce que rapportent les écritures -------------------------------------

  /// Dit où le tracé est désormais gardé. Vient de l'écriture elle-même.
  const factory PlanAction.targetedAt(SketchTarget at) = PlanTargetedAt;
}

final class PlanStart extends PlanAction {
  const PlanStart(this.anchor, {this.opensAtAnchor = false});
  final SketchAnchor anchor;
  final bool opensAtAnchor;
}

final class PlanAdopt extends PlanAction {
  const PlanAdopt(this.draft);
  final SketchDraft draft;
}

final class PlanClear extends PlanAction {
  const PlanClear();
}

final class PlanRelease extends PlanAction {
  const PlanRelease();
}

final class PlanContinue extends PlanAction {
  const PlanContinue({required this.planId, required this.edgeId});
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;
}

final class PlanGrab extends PlanAction {
  const PlanGrab(this.pointer);
  final WorldOffset pointer;
}

final class PlanExtend extends PlanAction {
  const PlanExtend(this.pointer, {this.endingAt});
  final WorldOffset pointer;
  final SketchAnchor? endingAt;
}

final class PlanErase extends PlanAction {
  const PlanErase(this.count);
  final int count;
}

final class PlanSnap extends PlanAction {
  const PlanSnap(this.sections);
  final List<SketchSection> sections;
}

final class PlanFail extends PlanAction {
  const PlanFail(this.failure);
  final Failure failure;
}

final class PlanChooseMobility extends PlanAction {
  const PlanChooseMobility(this.type);
  final MobilityType type;
}

final class PlanSeedMobility extends PlanAction {
  const PlanSeedMobility(this.type);
  final MobilityType? type;
}

final class PlanForgetInMemory extends PlanAction {
  const PlanForgetInMemory();
}

final class PlanStartOn extends PlanAction {
  const PlanStartOn({
    required this.planId,
    required this.edgeId,
    required this.position,
  });
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;
  final double position;
}

final class PlanAlong extends PlanAction {
  const PlanAlong(this.pointer, {required this.position});
  final WorldOffset pointer;
  final double position;
}

final class PlanOff extends PlanAction {
  const PlanOff(this.pointer);
  final WorldOffset pointer;
}

final class PlanReleaseOn extends PlanAction {
  const PlanReleaseOn(this.edgeId, this.position, {this.planId});
  final Id<StoredEdge> edgeId;
  final double position;
  final Id<StoredSketch>? planId;
}

final class PlanDrawLine extends PlanAction {
  const PlanDrawLine({required this.from, required this.joints, this.end});
  final WorldOffset from;
  final List<WorldOffset> joints;
  final WorldOffset? end;
}

final class PlanStartLine extends PlanAction {
  const PlanStartLine(this.id, this.a, this.b);
  final Id<StoredSketch> id;
  final WorldOffset a;
  final WorldOffset b;
}

final class PlanMoveLinePoint extends PlanAction {
  const PlanMoveLinePoint(this.id, this.index, this.point);
  final Id<StoredSketch> id;
  final int index;
  final WorldOffset point;
}

final class PlanInsertLinePoint extends PlanAction {
  const PlanInsertLinePoint(this.id, this.index, this.point);
  final Id<StoredSketch> id;
  final int index;
  final WorldOffset point;
}

final class PlanRemoveLinePoint extends PlanAction {
  const PlanRemoveLinePoint(this.id, this.index);
  final Id<StoredSketch> id;
  final int index;
}

final class PlanJoinLines extends PlanAction {
  const PlanJoinLines(this.id, this.index, this.onto, this.ontoIndex);
  final Id<StoredSketch> id;
  final int index;
  final Id<StoredSketch> onto;
  final int ontoIndex;
}

/// Calcule l'itinéraire qui passe par [points], dans la mobilité du crayon,
/// et en fait un calque neuf. [result] rend la raison si le routeur a échoué,
/// ou l'erreur de l'écriture : voir [PlanEditor.computeLine].
final class PlanComputeLine extends PlanAction {
  PlanComputeLine(this.points);
  final List<LatLng> points;

  final _done = Completer<RoutingFailure?>();
  Future<RoutingFailure?> get result => _done.future;
}

final class PlanDrop extends PlanAction {
  const PlanDrop(this.planIds, {this.along});
  final List<Id<StoredSketch>> planIds;
  final LayerChange? along;
}

final class PlanMergeAll extends PlanAction {
  const PlanMergeAll(this.planIds);
  final List<Id<StoredSketch>> planIds;
}

final class PlanMergeInto extends PlanAction {
  const PlanMergeInto(this.source, this.target);
  final Id<StoredSketch> source;
  final Id<StoredSketch> target;
}

final class PlanRouteMoved extends PlanAction {
  const PlanRouteMoved();
}

final class PlanRubThrough extends PlanAction {
  const PlanRubThrough(this.points, {required this.radius});
  final List<WorldOffset> points;
  final double radius;
}

final class PlanEndRub extends PlanAction {
  const PlanEndRub();
}

final class PlanCancelRub extends PlanAction {
  const PlanCancelRub();
}

final class PlanForgetRub extends PlanAction {
  const PlanForgetRub();
}

final class PlanSnapSeams extends PlanAction {
  const PlanSnapSeams(this.matched);
  final List<(RubSeam, List<LatLng>)> matched;
}

final class PlanTargetedAt extends PlanAction {
  const PlanTargetedAt(this.at);
  final SketchTarget at;
}

/// Après les écritures en cours, le tracé déjà gardé se ferme et la suite
/// part dans un calque neuf, en [type], accroché à son bout. Voir
/// [PlanAction.chooseMobility].
final class PlanReopenIn extends PlanAction {
  const PlanReopenIn(this.type);
  final MobilityType type;
}

/// Le dernier coup de gomme a laissé [seams] en recousant les trous.
final class PlanSeamsLeft extends PlanAction {
  const PlanSeamsLeft(this.seams);
  final List<RubSeam> seams;
}

/// Les plans ont changé par un autre geste : les coutures ne valent plus.
final class PlanSeamsGone extends PlanAction {
  const PlanSeamsGone();
}

/// Les plans viennent de revenir à une photo de l'historique : le tracé en
/// mémoire devient [draft].
final class PlanResumed extends PlanAction {
  const PlanResumed(this.draft);
  final SketchDraft? draft;
}
