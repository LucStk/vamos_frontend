part of 'plan_editor.dart';

/// Ce qu'une transition demande de faire hors de l'état : écrire, oublier,
/// revenir plus tard. Décrit, pas exécuté — [PlanEditor] l'exécute, dans la
/// file de l'historique, après avoir posé l'état.
///
/// C'est ce qui rend [planTransition] éprouvable sans dépôt ni attente : on
/// lit ce qu'elle demande au lieu de regarder ce qu'elle a fait.
sealed class PlanEffect {
  const PlanEffect();
}

/// Garde [draft] tel qu'il est maintenant : l'écriture part après les autres.
/// Si elle relisait l'état à ce moment-là, deux traits rapprochés n'en
/// feraient qu'un, et Annuler les déferait ensemble.
final class KeepDraft extends PlanEffect {
  const KeepDraft(this.draft);
  final SketchDraft? draft;
}

/// Oublie l'historique, et ce que le tracé effacé gardait en [at] — ou ce
/// qu'une écriture encore en route lui a choisi.
final class ForgetDraft extends PlanEffect {
  const ForgetDraft(this.at);
  final SketchTarget? at;
}

/// Fait [write], et en retient un pas de l'historique s'il a changé quelque
/// chose sur l'appareil. [along] : ce que le même geste a changé aux calques.
final class RecordWrite extends PlanEffect {
  const RecordWrite(this.write, {this.along});
  final PlanWrite write;
  final LayerChange? along;
}

/// Ce que le coup de gomme [rub] a effacé va sur l'appareil, et devient un pas
/// de l'historique.
final class CommitRub extends PlanEffect {
  const CommitRub(this.rub);
  final PlanRub rub;
}

/// Envoie [action] après les écritures en cours : elle se décidera sur l'état
/// qu'elles laissent.
final class AfterWrites extends PlanEffect {
  const AfterWrites(this.action);
  final PlanAction action;
}

/// Les plans ont changé ailleurs : ce qui en est tenu est à relire, et
/// l'historique ne peut plus y revenir.
final class PlansMovedElsewhere extends PlanEffect {
  const PlansMovedElsewhere();
}

/// Une écriture des plans gardés, en latitudes. [PlanEditor] la fait sur les
/// plans tels que le disque les a au moment où elle passe, pas tels que le
/// geste les a vus.
sealed class PlanWrite {
  const PlanWrite();
}

/// Un calque neuf, dessiné : part de [start] et passe par [points].
final class WriteDrawnLine extends PlanWrite {
  const WriteDrawnLine({
    required this.start,
    required this.points,
    required this.mobility,
  });
  final LatLng start;
  final List<LatLng> points;
  final MobilityType mobility;
}

/// Le calque ligne [id], de [points].
final class WriteLine extends PlanWrite {
  const WriteLine(this.id, this.points, this.mobility);
  final Id<StoredSketch> id;
  final List<LatLng> points;
  final MobilityType mobility;
}

/// Un point de la ligne [id] posé, ajouté ou retiré. Avec moins de deux
/// points, le calque disparaît.
final class WriteLineEdit extends PlanWrite {
  const WriteLineEdit(this.id, this.edit);
  final Id<StoredSketch> id;
  final LineEdit edit;
}

/// Ce que [WriteLineEdit] fait à la ligne.
sealed class LineEdit {
  const LineEdit();

  /// La ligne d'après. [RangeError] si l'index n'y est pas.
  List<LatLng> applyTo(List<LatLng> line);
}

final class MovePoint extends LineEdit {
  const MovePoint(this.index, this.at);
  final int index;
  final LatLng at;

  @override
  List<LatLng> applyTo(List<LatLng> line) => [...line]..[index] = at;
}

final class InsertPoint extends LineEdit {
  const InsertPoint(this.index, this.at);
  final int index;
  final LatLng at;

  @override
  List<LatLng> applyTo(List<LatLng> line) => [...line]..insert(index, at);
}

final class RemovePoint extends LineEdit {
  const RemovePoint(this.index);
  final int index;

  @override
  List<LatLng> applyTo(List<LatLng> line) => [...line]..removeAt(index);
}

/// Le bout [index] de la ligne [id] posé sur le bout [ontoIndex] de [onto].
final class WriteJoin extends PlanWrite {
  const WriteJoin(this.id, this.index, this.onto, this.ontoIndex);
  final Id<StoredSketch> id;
  final int index;
  final Id<StoredSketch> onto;
  final int ontoIndex;
}

/// Dans l'arête [edgeId] du plan [planId], la portion du sommet [from] au
/// sommet [to] remplacée par [points], dans la mobilité du calque.
final class WriteSplice extends PlanWrite {
  const WriteSplice(
    this.planId,
    this.edgeId, {
    required this.from,
    required this.to,
    required this.points,
    required this.sources,
  });
  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;
  final int from;
  final int to;
  final List<LatLng> points;
  final List<StoredSpan<GeometrySource>> sources;
}

/// Les calques [planIds] retirés.
final class WriteRemoval extends PlanWrite {
  const WriteRemoval(this.planIds);
  final List<Id<StoredSketch>> planIds;
}

/// Les calques [planIds] fondus dans le premier.
final class WriteMergeAll extends PlanWrite {
  const WriteMergeAll(this.planIds);
  final List<Id<StoredSketch>> planIds;
}

/// Le calque [source] fondu dans [target].
final class WriteMergeInto extends PlanWrite {
  const WriteMergeInto(this.source, this.target);
  final Id<StoredSketch> source;
  final Id<StoredSketch> target;
}

/// Les coutures de la gomme recalées, de la dernière à la première de chaque
/// arête.
final class WriteSeams extends PlanWrite {
  const WriteSeams(this.matched);
  final List<(RubSeam, List<LatLng>)> matched;
}

/// L'itinéraire qui passe par [points], calculé par le serveur, dans un
/// calque neuf. [action] apprend comment ça s'est passé.
final class WriteComputed extends PlanWrite {
  const WriteComputed(this.action, this.mobility);
  final PlanComputeLine action;
  final MobilityType mobility;
}
