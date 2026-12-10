import 'package:trip_application/src/route/application/sketch_projector.dart';
import 'package:trip_application/src/route/sketch/sketch_anchor.dart';
import 'package:trip_application/src/route/sketch/sketch_draft.dart';
import 'package:trip_application/src/route/sketch/sketch_history.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Du plan gardé vers le tampon d'édition.
///
/// C'est ici que l'on revient du monde des données vers celui de l'écran :
/// des latitudes vers les coordonnées monde, par le pont du projecteur.
extension StoredSketchRestore on StoredSketch {
  /// Le tracé de [edge], prêt à être adopté par l'éditeur : il repart du
  /// premier bout de la ligne.
  SketchDraft draftOf(StoredEdge edge, {required SketchProjector projector}) {
    final from = node(edge.from);

    return SketchDraft.restored(
      // Le tracé repris sait d'où il vient : ses prochains enregistrements
      // réécriront cette arête au lieu d'en créer une autre.
      target: (planId: id, edgeId: edge.id),
      startAnchor: PlanSketchAnchor(
        planId: id,
        spot: PlanNodeSpot(from.id),
        point: projector.toWorld(from.point),
      ),
      endAnchor: null,
      opensAtAnchor: edge.opensAtAnchor,
      points: [for (final p in draftPointsOf(edge)) projector.toWorld(p)],
      sources: [
        for (final s in edge.draftSources) SketchSpan(s.startIndex, s.value),
      ],
      mobilities: [
        for (final s in edge.draftMobilities) SketchSpan(s.startIndex, s.value),
      ],
    );
  }
}
