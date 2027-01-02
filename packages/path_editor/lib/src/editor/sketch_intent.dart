part of 'sketch_editor.dart';

/// Ce qu'un geste ou une commande veut dire pour les tracés : l'entrée de la
/// machine de [SketchEditor].
///
/// Une action ne fait rien. Elle décrit une intention ; [sketchTransition] en
/// tire l'état d'après et les écritures à lancer, et [SketchEditor.dispatch]
/// les exécute. Les modes de la carte n'envoient que ça : tout ce qui demande
/// de connaître le tracé se décide dans la transition.
///
/// Les constructeurs nommés portent le nom de l'intention, pour s'écrire en
/// raccourci là où une action est attendue : `editor.dispatch(.grab(p))`.
sealed class SketchIntent {
  const SketchIntent();

  // --- Le crayon -----------------------------------------------------------

  /// Ouvre un tracé à [anchor], et abandonne celui d'avant.
  const factory SketchIntent.start(SketchAnchor anchor, {bool opensAtAnchor}) =
      SketchStart;

  /// Le tracé devient [draft] : un tracé repris du disque, ou celui qu'un
  /// aperçu vient de construire.
  const factory SketchIntent.adopt(SketchDraft draft) = SketchAdopt;

  /// Oublie le tracé, sur l'appareil comme en mémoire, et l'historique avec.
  /// On efface aussi quand le tracé vient de devenir de la route, et revenir
  /// à une photo d'avant le doublerait.
  const factory SketchIntent.clear() = SketchClear;

  /// Le doigt se lève : le geste devient une action annulable, et ce qui est
  /// tracé mérite le disque. Parti d'une arête gardée, le trait y greffe une
  /// branche, à l'endroit où le doigt l'a quittée.
  const factory SketchIntent.release() = SketchRelease;

  /// Reprend l'arête gardée [edgeId] là où elle s'arrête : le crayon s'y
  /// pose, et le trait qui suit la prolonge.
  const factory SketchIntent.continueSketch({
    required Id<StoredSketch> sketchId,
    required Id<StoredEdge> edgeId,
  }) = SketchContinue;

  /// Retient où le pointeur a saisi le crayon.
  const factory SketchIntent.grab(WorldOffset pointer) = SketchGrab;

  /// Allonge le geste en cours, et accroche — ou décroche — son arrivée.
  const factory SketchIntent.extend(
    WorldOffset pointer, {
    SketchAnchor? endingAt,
  }) = SketchExtend;

  /// Efface les [count] derniers points du tracé.
  const factory SketchIntent.erase(int count) = SketchErase;

  /// Remplace [stroke] par son recalage sur les voies, là où il est gardé
  /// maintenant. Sans effet s'il n'y est plus : annulé ou effacé entre-temps.
  ///
  /// Refusée pendant un geste : les tracés ne bougent pas sous le doigt.
  const factory SketchIntent.snap(
    DrawnStroke stroke,
    List<SketchSection> sections,
  ) = SketchSnap;

  /// Retient l'échec d'une demande sur ce tracé, pour le panneau.
  const factory SketchIntent.fail(Failure failure) = SketchFail;

  /// Choisit la mobilité des gestes à venir. Un calque n'a qu'une mobilité :
  /// en changer au milieu d'un tracé déjà gardé le ferme, et la suite part
  /// dans un calque neuf, accroché à son bout.
  const factory SketchIntent.chooseMobility(MobilityType type) =
      SketchChooseMobility;

  /// Sème [type] comme mobilité du crayon, à défaut de choix déjà fait.
  const factory SketchIntent.seedMobility(MobilityType? type) =
      SketchSeedMobility;

  /// Laisse le tracé sur l'appareil et le retire de la mémoire : on quitte
  /// l'outil, la carte le reprendra de là.
  const factory SketchIntent.forgetInMemory() = SketchForgetInMemory;

  // --- Repasser sur un tracé gardé -----------------------------------------

  /// Ouvre un tracé sur l'arête gardée [edgeId], au sommet le plus proche de
  /// [position] : le trait qui suit la redessine s'il se lève sur elle
  /// ([releaseOn]), et y greffe une branche sinon ([release]).
  const factory SketchIntent.startOnSketch({
    required Id<StoredSketch> sketchId,
    required Id<StoredEdge> edgeId,
    required double position,
  }) = SketchStartOn;

  /// Le doigt parti d'une arête gardée est sur elle : en [position] sur sa
  /// polyligne, en [pointer] sur la carte.
  const factory SketchIntent.alongSketch(
    WorldOffset pointer, {
    required double position,
  }) = SketchAlong;

  /// Le doigt parti d'une arête gardée l'a quittée : le trait va où il est.
  const factory SketchIntent.offSketch(WorldOffset pointer) = SketchOff;

  /// Le doigt se lève sur l'arête gardée [edgeId], en [position] sur elle.
  /// Un trait parti de cette même arête redessine la portion qui va de son
  /// départ jusqu'ici ; tout autre trait se lève comme d'habitude.
  const factory SketchIntent.releaseOn(
    Id<StoredEdge> edgeId,
    double position, {
    Id<StoredSketch>? sketchId,
  }) = SketchReleaseOn;

  // --- Les lignes ----------------------------------------------------------

  /// Tire une ligne droite, ou une multiligne : un calque neuf, qui part de
  /// [from] puis passe par [joints], et s'arrête en [end] s'il est donné.
  const factory SketchIntent.drawLine({
    required WorldOffset from,
    required List<WorldOffset> joints,
    WorldOffset? end,
  }) = SketchDrawLine;

  /// Fait de [a] et [b] le calque ligne [id], dans la mobilité du crayon.
  const factory SketchIntent.startLine(
    Id<StoredSketch> id,
    WorldOffset a,
    WorldOffset b,
  ) = SketchStartLine;

  /// Déplace le point [index] de la ligne [id] en [point].
  const factory SketchIntent.moveLinePoint(
    Id<StoredSketch> id,
    int index,
    WorldOffset point,
  ) = SketchMoveLinePoint;

  /// Ajoute un point en [point] à la ligne [id] : il devient son point
  /// [index].
  const factory SketchIntent.insertLinePoint(
    Id<StoredSketch> id,
    int index,
    WorldOffset point,
  ) = SketchInsertLinePoint;

  /// Retire le point [index] de la ligne [id]. Avec moins de deux points, ce
  /// n'est plus une ligne : le calque disparaît.
  const factory SketchIntent.removeLinePoint(Id<StoredSketch> id, int index) =
      SketchRemoveLinePoint;

  /// Le bout [index] de la ligne [id] est lâché sur le bout [ontoIndex] de la
  /// ligne [onto]. De même mobilité, elles n'en font plus qu'une ; sinon le
  /// bout se pose seulement sur l'autre.
  const factory SketchIntent.joinLines(
    Id<StoredSketch> id,
    int index,
    Id<StoredSketch> onto,
    int ontoIndex,
  ) = SketchJoinLines;

  // --- Les calques ---------------------------------------------------------

  /// Supprime le calque [sketchId] en entier.
  factory SketchIntent.dropSketch(Id<StoredSketch> sketchId) =>
      SketchDrop([sketchId]);

  /// Supprime les calques [sketchIds] en entier, en un seul pas. [along] : ce
  /// que la même suppression a changé aux calques, rangé dans ce pas.
  const factory SketchIntent.dropSketches(
    List<Id<StoredSketch>> sketchIds, {
    LayerChange? along,
  }) = SketchDrop;

  /// Fond les calques [sketchIds] en un seul, le premier. Refusée si l'un ne
  /// touche pas les autres bout à bout, ou n'a pas leur mobilité.
  const factory SketchIntent.mergeAll(List<Id<StoredSketch>> sketchIds) =
      SketchMergeAll;

  /// Fond le calque [source] dans [target]. Refusée s'ils ne se touchent pas
  /// bout à bout ou n'ont pas la même mobilité.
  const factory SketchIntent.mergeInto(
    Id<StoredSketch> source,
    Id<StoredSketch> target,
  ) = SketchMergeInto;

  /// La route a avancé sur un tracé, ou reculé dans un : le serveur a écrit
  /// les tracés avec elle, ceux d'ici sont à relire.
  const factory SketchIntent.routeMovedSketches() = SketchRouteMoved;

  // --- La gomme ------------------------------------------------------------

  /// Le doigt de la gomme passe par [points] : ce qui est à moins de [radius]
  /// de son chemin s'efface, à l'écran seulement.
  const factory SketchIntent.rubThrough(
    List<WorldOffset> points, {
    required double radius,
  }) = SketchRubThrough;

  /// Le doigt de la gomme se lève : ce qu'il a effacé va sur l'appareil.
  const factory SketchIntent.endRub() = SketchEndRub;

  /// Le système a repris le doigt : rien de ce coup de gomme ne reste.
  const factory SketchIntent.cancelRub() = SketchCancelRub;

  /// On quitte la gomme : la carte montre de nouveau le disque.
  const factory SketchIntent.forgetRub() = SketchForgetRub;

  /// Remplace des segments laissés par la gomme par leur recalage sur les
  /// voies : [matched] donne, pour chacun, les points à poser entre ses
  /// deux bouts.
  const factory SketchIntent.snapSeams(List<(RubSeam, List<LatLng>)> matched) =
      SketchSnapSeams;

  // --- Ce que rapportent les écritures -------------------------------------

  /// Dit où le tracé est désormais gardé. Vient de l'écriture elle-même.
  const factory SketchIntent.targetedAt(SketchTarget at) = SketchTargetedAt;
}

final class SketchStart extends SketchIntent {
  const SketchStart(this.anchor, {this.opensAtAnchor = false});
  final SketchAnchor anchor;
  final bool opensAtAnchor;
}

final class SketchAdopt extends SketchIntent {
  const SketchAdopt(this.draft);
  final SketchDraft draft;
}

final class SketchClear extends SketchIntent {
  const SketchClear();
}

final class SketchRelease extends SketchIntent {
  const SketchRelease();
}

final class SketchContinue extends SketchIntent {
  const SketchContinue({required this.sketchId, required this.edgeId});
  final Id<StoredSketch> sketchId;
  final Id<StoredEdge> edgeId;
}

final class SketchGrab extends SketchIntent {
  const SketchGrab(this.pointer);
  final WorldOffset pointer;
}

final class SketchExtend extends SketchIntent {
  const SketchExtend(this.pointer, {this.endingAt});
  final WorldOffset pointer;
  final SketchAnchor? endingAt;
}

final class SketchErase extends SketchIntent {
  const SketchErase(this.count);
  final int count;
}

final class SketchSnap extends SketchIntent {
  const SketchSnap(this.stroke, this.sections);
  final DrawnStroke stroke;
  final List<SketchSection> sections;
}

final class SketchFail extends SketchIntent {
  const SketchFail(this.failure);
  final Failure failure;
}

final class SketchChooseMobility extends SketchIntent {
  const SketchChooseMobility(this.type);
  final MobilityType type;
}

final class SketchSeedMobility extends SketchIntent {
  const SketchSeedMobility(this.type);
  final MobilityType? type;
}

final class SketchForgetInMemory extends SketchIntent {
  const SketchForgetInMemory();
}

final class SketchStartOn extends SketchIntent {
  const SketchStartOn({
    required this.sketchId,
    required this.edgeId,
    required this.position,
  });
  final Id<StoredSketch> sketchId;
  final Id<StoredEdge> edgeId;
  final double position;
}

final class SketchAlong extends SketchIntent {
  const SketchAlong(this.pointer, {required this.position});
  final WorldOffset pointer;
  final double position;
}

final class SketchOff extends SketchIntent {
  const SketchOff(this.pointer);
  final WorldOffset pointer;
}

final class SketchReleaseOn extends SketchIntent {
  const SketchReleaseOn(this.edgeId, this.position, {this.sketchId});
  final Id<StoredEdge> edgeId;
  final double position;
  final Id<StoredSketch>? sketchId;
}

final class SketchDrawLine extends SketchIntent {
  const SketchDrawLine({required this.from, required this.joints, this.end});
  final WorldOffset from;
  final List<WorldOffset> joints;
  final WorldOffset? end;
}

final class SketchStartLine extends SketchIntent {
  const SketchStartLine(this.id, this.a, this.b);
  final Id<StoredSketch> id;
  final WorldOffset a;
  final WorldOffset b;
}

final class SketchMoveLinePoint extends SketchIntent {
  const SketchMoveLinePoint(this.id, this.index, this.point);
  final Id<StoredSketch> id;
  final int index;
  final WorldOffset point;
}

final class SketchInsertLinePoint extends SketchIntent {
  const SketchInsertLinePoint(this.id, this.index, this.point);
  final Id<StoredSketch> id;
  final int index;
  final WorldOffset point;
}

final class SketchRemoveLinePoint extends SketchIntent {
  const SketchRemoveLinePoint(this.id, this.index);
  final Id<StoredSketch> id;
  final int index;
}

final class SketchJoinLines extends SketchIntent {
  const SketchJoinLines(this.id, this.index, this.onto, this.ontoIndex);
  final Id<StoredSketch> id;
  final int index;
  final Id<StoredSketch> onto;
  final int ontoIndex;
}

/// Calcule l'itinéraire qui passe par [points], dans la mobilité du crayon,
/// et en fait un calque neuf. [result] rend la raison si le routeur a échoué,
/// ou l'erreur de l'écriture : voir [SketchEditor.computeLine].
final class SketchComputeLine extends SketchIntent {
  SketchComputeLine(this.points);
  final List<LatLng> points;

  final _done = Completer<RoutingFailure?>();
  Future<RoutingFailure?> get result => _done.future;
}

final class SketchDrop extends SketchIntent {
  const SketchDrop(this.sketchIds, {this.along});
  final List<Id<StoredSketch>> sketchIds;
  final LayerChange? along;
}

final class SketchMergeAll extends SketchIntent {
  const SketchMergeAll(this.sketchIds);
  final List<Id<StoredSketch>> sketchIds;
}

final class SketchMergeInto extends SketchIntent {
  const SketchMergeInto(this.source, this.target);
  final Id<StoredSketch> source;
  final Id<StoredSketch> target;
}

final class SketchRouteMoved extends SketchIntent {
  const SketchRouteMoved();
}

final class SketchRubThrough extends SketchIntent {
  const SketchRubThrough(this.points, {required this.radius});
  final List<WorldOffset> points;
  final double radius;
}

final class SketchEndRub extends SketchIntent {
  const SketchEndRub();
}

final class SketchCancelRub extends SketchIntent {
  const SketchCancelRub();
}

final class SketchForgetRub extends SketchIntent {
  const SketchForgetRub();
}

final class SketchSnapSeams extends SketchIntent {
  const SketchSnapSeams(this.matched);
  final List<(RubSeam, List<LatLng>)> matched;
}

final class SketchTargetedAt extends SketchIntent {
  const SketchTargetedAt(this.at);
  final SketchTarget at;
}

/// Après les écritures en cours, le tracé déjà gardé se ferme et la suite
/// part dans un calque neuf, en [type], accroché à son bout. Voir
/// [SketchIntent.chooseMobility].
final class SketchReopenIn extends SketchIntent {
  const SketchReopenIn(this.type);
  final MobilityType type;
}

/// L'arête [at] vient d'être recalée sur l'appareil : le crayon posé sur elle,
/// sans avoir encore dessiné, la suit.
final class SketchReanchor extends SketchIntent {
  const SketchReanchor(this.at);
  final SketchTarget at;
}

/// Le dernier coup de gomme a laissé [seams] en recousant les trous.
final class SketchSeamsLeft extends SketchIntent {
  const SketchSeamsLeft(this.seams);
  final List<RubSeam> seams;
}

/// Les tracés ont changé par un autre geste : les coutures ne valent plus.
final class SketchSeamsGone extends SketchIntent {
  const SketchSeamsGone();
}

/// Les tracés viennent de revenir à une photo de l'historique : le tracé en
/// mémoire devient [draft].
final class SketchResumed extends SketchIntent {
  const SketchResumed(this.draft);
  final SketchDraft? draft;
}
