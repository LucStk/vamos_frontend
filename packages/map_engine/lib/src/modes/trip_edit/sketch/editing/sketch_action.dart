import 'package:domain_core/domain_core.dart';
import 'package:map_engine/src/domain/domain.dart';

/// Action atomique sur le tracé, empilée dans [SketchHistory].
///
/// Chaque action est immutable et décrit un geste de l'utilisateur.
sealed class SketchAction {
  const SketchAction();
}

/// Ajoute des points au bout du tracé (un drag continu).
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

/// Remplace tout le tracé par un chemin recalé (sketch_matching).
final class SnapAction extends SketchAction {
  const SnapAction(this.path);

  /// Le chemin recalé qui remplace les points courants.
  final List<WorldOffset> path;
}
