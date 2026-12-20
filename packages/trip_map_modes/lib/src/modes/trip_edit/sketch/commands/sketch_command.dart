import 'package:domain_core/domain_core.dart';

import 'package:map_engine/map_engine.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/src/app_scope.dart';
import 'package:path_editor/path_editor.dart';

sealed class SketchCommand<R extends Object> extends Command<R> {
  const SketchCommand();
}

/// Rend le tracé d'une arête gardée, pour le reprendre dans l'outil.
///
/// Un résultat nul n'enchaîne rien : l'arête a disparu entre le geste et sa
/// lecture, et l'utilisateur reste où il est.
final class ResumeSketch extends SketchCommand<SketchDraft> {
  const ResumeSketch({
    required this.tripId,
    required this.sketchId,
    required this.edgeId,
  });
  final TripId tripId;
  final Id<StoredSketch> sketchId;
  final Id<StoredEdge> edgeId;

  @override
  Future<SketchDraft?> handle(AppCommandScope h) =>
      h.forTrip(tripId).sketchEditor.loadSketch(sketchId, edgeId);
}
