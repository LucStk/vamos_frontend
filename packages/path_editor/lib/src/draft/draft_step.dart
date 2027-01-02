import 'package:domain_core/domain_core.dart';
import 'package:path_editor/src/draft/sketch_history.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/mobility_type.dart';

/// Portion homogène d'un tracé : ses points, et d'où vient sa géométrie.
///
/// Un recalage (`tile_analysis`) produit des portions alternées :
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

/// Un trait qui vient d'être dessiné : ce qu'un recalage peut suivre.
///
/// Il se désigne par ses points, et non par sa place : pendant qu'on le
/// recale, le tracé peut s'allonger, changer de main ou revenir en arrière.
final class DrawnStroke {
  const DrawnStroke({
    required this.from,
    required this.points,
    required this.mobility,
  });

  /// Le point du tracé d'où il part. Il n'en fait pas partie : le recalage en
  /// a besoin pour ne pas décoller de ce qui précède.
  final WorldOffset from;

  /// Dans l'ordre du tracé qui le garde.
  final List<WorldOffset> points;

  final MobilityType mobility;

  /// Les deux traits ont un point en commun.
  bool shares(DrawnStroke other) =>
      points.any((a) => other.points.any((b) => samePoint(a, b)));
}

/// Un tracé relu de ses latitudes revient au même point à un arrondi près.
/// Le monde tient dans 256 unités : la tolérance vaut environ un centimètre.
bool samePoint(WorldOffset a, WorldOffset b) =>
    (a.value - b.value).distance < 1e-7;

/// À défaut de choix de l'utilisateur, la marche.
const kDefaultMobility = MobilityType.walk;

/// Action atomique sur le tracé, empilée dans [SketchHistory].
///
/// Chaque action est immutable et décrit un geste de l'utilisateur.
sealed class DraftStep {
  const DraftStep();
}

/// Ajoute des points au bout du tracé (un drag continu, ou un point posé).
/// Ce qui est dessiné à main levée est [GeometrySource.drawn].
final class AppendStep extends DraftStep {
  const AppendStep(this.points, this.mobility);

  /// Points ajoutés par ce geste, dans l'ordre.
  final List<WorldOffset> points;

  /// La mobilité dans laquelle ce geste a été dessiné. Portée par l'action et
  /// non lue au moment du rejeu : annuler puis rétablir doit redonner la même
  /// portion, même si l'utilisateur a changé de mobilité entre-temps.
  final MobilityType mobility;
}

/// Efface les `count` derniers points du tracé résolu.
final class EraseStep extends DraftStep {
  const EraseStep(this.count);
  final int count;
}

/// Remplace les [count] points qui commencent à [at] par un chemin recalé
/// (`tile_analysis`), découpé selon ce que le recalage a trouvé.
///
/// Un trait, et lui seul : ce qui l'entoure garde sa géométrie, recalée ou
/// non. Aucune mobilité portée ici, contrairement à [AppendStep] : les points
/// posés prennent celle des points remplacés.
final class SnapStep extends DraftStep {
  const SnapStep(this.sections, {required this.at, required this.count});

  final int at;
  final int count;

  /// Les portions du chemin recalé, dans l'ordre.
  final List<SketchSection> sections;
}
