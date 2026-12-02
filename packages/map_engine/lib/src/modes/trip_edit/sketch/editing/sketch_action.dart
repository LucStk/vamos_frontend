import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';

/// Portion homogène d'un tracé : ses points, et d'où vient sa géométrie.
///
/// Un recalage (`sketch_matching`) produit des portions alternées :
/// [GeometrySource.matched] là où le tracé suit une voie connue du client,
/// [GeometrySource.drawn] là où il garde le dessin. C'est la même découpe que
/// le calque d'édition côté serveur, à un décalage d'indices près.
final class SketchSection {
  const SketchSection({required this.points, required this.source});

  /// Dans l'ordre du tracé. Le point de jonction avec la portion précédente
  /// n'est pas répété.
  final List<WorldOffset> points;

  final GeometrySource source;
}

/// Action atomique sur le tracé, empilée dans [SketchHistory].
///
/// Chaque action est immutable et décrit un geste de l'utilisateur.
sealed class SketchAction {
  const SketchAction();
}

/// Ajoute des points au bout du tracé (un drag continu, ou un point posé).
/// Ce qui est dessiné à main levée est [GeometrySource.drawn].
final class AppendAction extends SketchAction {
  const AppendAction(this.points);

  /// Points ajoutés par ce geste, dans l'ordre.
  final List<WorldOffset> points;
}

/// Efface les `count` derniers points du tracé résolu.
final class EraseAction extends SketchAction {
  const EraseAction(this.count);
  final int count;
}

/// Remplace tout le tracé par un chemin recalé (`sketch_matching`), découpé
/// selon ce que le recalage a trouvé.
final class SnapAction extends SketchAction {
  const SnapAction(this.sections);

  /// Les portions du chemin recalé, dans l'ordre.
  final List<SketchSection> sections;
}
