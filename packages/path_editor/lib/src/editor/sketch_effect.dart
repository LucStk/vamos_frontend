part of 'sketch_editor.dart';

/// Ce qu'une transition demande de faire hors de l'état : écrire, oublier,
/// revenir plus tard. Décrit, pas exécuté — [SketchEditor] l'exécute, dans la
/// file de l'historique, après avoir posé l'état.
///
/// C'est ce qui rend [sketchTransition] éprouvable sans dépôt ni attente : on
/// lit ce qu'elle demande au lieu de regarder ce qu'elle a fait.
sealed class SketchEffect {
  const SketchEffect();
}

/// Garde [draft] tel qu'il est maintenant : l'écriture part après les autres.
/// Si elle relisait l'état à ce moment-là, deux traits rapprochés n'en
/// feraient qu'un, et Annuler les déferait ensemble.
final class KeepDraft extends SketchEffect {
  const KeepDraft(this.draft);
  final SketchDraft? draft;
}

/// Un trait vient d'être achevé : on peut le recaler.
final class StrokeDrawn extends SketchEffect {
  const StrokeDrawn(this.stroke);
  final DrawnStroke stroke;
}

/// Oublie l'historique, et ce que le tracé effacé gardait en [at] — ou ce
/// qu'une écriture encore en route lui a choisi.
final class ForgetDraft extends SketchEffect {
  const ForgetDraft(this.at);
  final SketchTarget? at;
}

/// Fait [write], et en retient un pas de l'historique s'il a changé quelque
/// chose sur l'appareil. [along] : ce que le même geste a changé aux calques.
final class RecordWrite extends SketchEffect {
  const RecordWrite(this.write, {this.along});
  final SketchWrite write;
  final LayerChange? along;
}

/// Ce que le coup de gomme [rub] a effacé va sur l'appareil, et devient un pas
/// de l'historique.
final class CommitRub extends SketchEffect {
  const CommitRub(this.rub);
  final SketchRub rub;
}

/// Envoie [action] après les écritures en cours : elle se décidera sur l'état
/// qu'elles laissent.
final class AfterWrites extends SketchEffect {
  const AfterWrites(this.action);
  final SketchIntent action;
}

/// Les tracés ont changé ailleurs : ce qui en est tenu est à relire, et
/// l'historique ne peut plus y revenir.
final class SketchesMovedElsewhere extends SketchEffect {
  const SketchesMovedElsewhere();
}

/// Une écriture des tracés gardés, en latitudes. [SketchEditor] la fait sur les
/// tracés tels que le disque les a au moment où elle passe, pas tels que le
/// geste les a vus.
sealed class SketchWrite {
  const SketchWrite();
}

/// Un calque neuf, dessiné : part de [start] et passe par [points].
final class WriteDrawnLine extends SketchWrite {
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
final class WriteLine extends SketchWrite {
  const WriteLine(this.id, this.points, this.mobility);
  final Id<StoredSketch> id;
  final List<LatLng> points;
  final MobilityType mobility;
}

/// Un point de la ligne [id] posé, ajouté ou retiré. Avec moins de deux
/// points, le calque disparaît.
final class WriteLineEdit extends SketchWrite {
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
final class WriteJoin extends SketchWrite {
  const WriteJoin(this.id, this.index, this.onto, this.ontoIndex);
  final Id<StoredSketch> id;
  final int index;
  final Id<StoredSketch> onto;
  final int ontoIndex;
}

/// Dans l'arête [edgeId] du tracé [sketchId], la portion du sommet [from] au
/// sommet [to] remplacée par [points], dans la mobilité du calque.
final class WriteSplice extends SketchWrite {
  const WriteSplice(
    this.sketchId,
    this.edgeId, {
    required this.from,
    required this.to,
    required this.points,
    required this.sources,
  });
  final Id<StoredSketch> sketchId;
  final Id<StoredEdge> edgeId;
  final int from;
  final int to;
  final List<LatLng> points;
  final List<StoredSpan<GeometrySource>> sources;
}

/// Les calques [sketchIds] retirés.
final class WriteRemoval extends SketchWrite {
  const WriteRemoval(this.sketchIds);
  final List<Id<StoredSketch>> sketchIds;
}

/// Les calques [sketchIds] fondus dans le premier.
final class WriteMergeAll extends SketchWrite {
  const WriteMergeAll(this.sketchIds);
  final List<Id<StoredSketch>> sketchIds;
}

/// Le calque [source] fondu dans [target].
final class WriteMergeInto extends SketchWrite {
  const WriteMergeInto(this.source, this.target);
  final Id<StoredSketch> source;
  final Id<StoredSketch> target;
}

/// Le trait [stroke] recalé, dans le tracé qui le garde.
final class WriteSnap extends SketchWrite {
  const WriteSnap(this.stroke, this.sections);
  final DrawnStroke stroke;
  final List<SketchSection> sections;
}

/// Les coutures de la gomme recalées, de la dernière à la première de chaque
/// arête.
final class WriteSeams extends SketchWrite {
  const WriteSeams(this.matched);
  final List<(RubSeam, List<LatLng>)> matched;
}

/// L'itinéraire qui passe par [points], calculé par le serveur, dans un
/// calque neuf. [action] apprend comment ça s'est passé.
final class WriteComputed extends SketchWrite {
  const WriteComputed(this.action, this.mobility);
  final SketchComputeLine action;
  final MobilityType mobility;
}
