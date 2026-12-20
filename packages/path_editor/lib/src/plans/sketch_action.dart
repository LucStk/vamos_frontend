import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/domain/geometry_source.dart';
import 'package:path_editor/src/domain/mobility_type.dart';
import 'package:path_editor/src/plans/sketch_history.dart';

/// Portion homogène d'un tracé : ses points, et d'où vient sa géométrie.
///
/// Un recalage (`sketch_matching`) produit des portions alternées :
/// [GeometrySource.matched] là où le tracé suit une voie connue du client,
/// [GeometrySource.drawn] là où il garde le dessin. C'est la même découpe que
/// la piste d'édition côté serveur, à un décalage d'indices près.
final class SketchSection {
  const SketchSection({required this.points, required this.source});

  /// Dans l'ordre du tracé. Le point de jonction avec la portion précédente
  /// n'est pas répété.
  final List<WorldOffset> points;

  final GeometrySource source;
}

/// À défaut de choix de l'utilisateur, la marche.
const kDefaultMobility = MobilityType.walk;

/// Action atomique sur le tracé, empilée dans [SketchHistory].
///
/// Chaque action est immutable et décrit un geste de l'utilisateur.
sealed class SketchAction {
  const SketchAction();
}

/// Ajoute des points au bout du tracé (un drag continu, ou un point posé).
/// Ce qui est dessiné à main levée est [GeometrySource.drawn].
final class AppendAction extends SketchAction {
  const AppendAction(this.points, this.mobility);

  /// Points ajoutés par ce geste, dans l'ordre.
  final List<WorldOffset> points;

  /// La mobilité dans laquelle ce geste a été dessiné. Portée par l'action et
  /// non lue au moment du rejeu : annuler puis rétablir doit redonner la même
  /// portion, même si l'utilisateur a changé de mobilité entre-temps.
  final MobilityType mobility;
}

/// Efface les `count` derniers points du tracé résolu.
final class EraseAction extends SketchAction {
  const EraseAction(this.count);
  final int count;
}

/// Remplace la dernière portion du tracé par un chemin recalé
/// (`sketch_matching`), découpé selon ce que le recalage a trouvé.
///
/// La dernière portion seulement : un recalage suit un seul réseau, et c'est
/// celui de la mobilité dans laquelle cette portion a été dessinée. Ce qui
/// précède garde sa mobilité et sa géométrie.
///
/// Aucune mobilité portée ici, contrairement à [AppendAction] : celle de la
/// portion remplacée est déterminée par les actions qui précèdent, donc le
/// rejeu la retrouve.
final class SnapAction extends SketchAction {
  const SnapAction(this.sections);

  /// Les portions du chemin recalé, dans l'ordre.
  final List<SketchSection> sections;
}
