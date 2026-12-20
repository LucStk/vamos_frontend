import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/model/geometry_source.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// L'arête qu'une session d'édition est en train d'écrire.
///
/// Null tant que la session n'a rien gardé : son premier enregistrement lui en
/// donnera une.
typedef SketchTarget = ({Id<StoredSketch> sketchId, Id<StoredEdge> edgeId});

/// D'où part un tracé.
sealed class SketchOrigin {
  const SketchOrigin({required this.point});

  /// Où l'ancre est. Le tracé en part, donc ce point ouvre sa polyligne.
  final LatLng point;
}

/// D'un point libre — de la route ou d'un calque : le tracé est un calque
/// neuf, qui ne tient à rien.
final class PointOrigin extends SketchOrigin {
  const PointOrigin({required super.point});
}

/// D'un nœud d'un tracé : la branche y est déjà accrochée, et on la reprend.
///
/// Rien à fourcher, donc : son enregistrement réécrit son arête, que le
/// tracé retrouve par sa cible.
final class NodeOrigin extends SketchOrigin {
  const NodeOrigin({
    required this.sketchId,
    required this.nodeId,
    required super.point,
  });

  final Id<StoredSketch> sketchId;
  final Id<StoredNode> nodeId;
}

/// Ce qu'une session d'édition veut garder.
///
/// [points] et les deux pistes sont dans le repère du tampon d'édition :
/// l'ancre n'en fait pas partie, sauf si le tracé s'ouvre sur elle
/// ([opensAtAnchor]). C'est [line] et les deux getters qui les ramènent au
/// repère d'une arête — un seul endroit sait ce décalage.
final class DraftWrite {
  const DraftWrite({
    required this.origin,
    required this.points,
    required this.sources,
    required this.mobilities,
    this.opensAtAnchor = false,
    this.target,
    this.title,
  });

  final SketchOrigin origin;
  final List<LatLng> points;
  final List<StoredSpan<GeometrySource>> sources;
  final List<StoredSpan<MobilityType>> mobilities;

  final bool opensAtAnchor;

  /// Où la session a déjà écrit, s'il y a lieu.
  final SketchTarget? target;

  final String? title;

  /// La polyligne de l'arête : l'ancre, puis ce qui a été dessiné.
  List<LatLng> get line => opensAtAnchor ? points : [origin.point, ...points];

  List<StoredSpan<GeometrySource>> get edgeSources =>
      spansFromDraft(sources, opensAtAnchor: opensAtAnchor);

  List<StoredSpan<MobilityType>> get edgeMobilities =>
      spansFromDraft(mobilities, opensAtAnchor: opensAtAnchor);
}

/// Le tracé à garder pour [write], et l'arête où la session vit désormais.
///
/// Seul endroit qui décide entre les façons d'écrire un tracé :
///
/// - la session a déjà écrit quelque part → on remplace la géométrie de cette
///   arête, sans toucher au reste du tracé ;
/// - sinon → un calque neuf, d'une seule arête, sous [newSketchId] : le tracé
///   d'où il part, s'il y en a un, ne change pas.
///
/// [sketches] sont ceux déjà gardés pour le voyage. Si la cible a disparu entre
/// deux gestes — le tracé effacé ailleurs — le trait repart dans un tracé neuf
/// plutôt que d'être perdu.
({StoredSketch sketch, SketchTarget at}) writeSketch({
  required List<StoredSketch> sketches,
  required DraftWrite write,
  required Id<StoredSketch> newSketchId,
}) {
  final target = write.target;
  if (target != null) {
    final found = _edgeOf(sketches, target.sketchId, target.edgeId);
    if (found != null) {
      return (
        sketch: found.sketch.withEdgeGeometry(
          found.edge,
          points: write.line,
          sources: write.edgeSources,
          mobilities: write.edgeMobilities,
          opensAtAnchor: write.opensAtAnchor,
        ),
        at: target,
      );
    }
  }

  return switch (write.origin) {
    PointOrigin() => _asNewSketch(write, newSketchId),
    // Une branche reprise dont l'arête a disparu entre-temps : il n'y a plus
    // rien où l'accrocher, et refourcher n'aurait pas de sens.
    NodeOrigin() => throw const FormatException(
      'branche reprise sans son arête',
    ),
  };
}

/// Un tracé neuf, d'une seule arête.
({StoredSketch sketch, SketchTarget at}) _asNewSketch(
  DraftWrite write,
  Id<StoredSketch> newSketchId,
) {
  final sketch = StoredSketch.singleEdge(
    id: newSketchId,
    // Le repère du tampon : `singleEdge` fait le décalage lui-même.
    points: write.points,
    sources: write.sources,
    mobilities: write.mobilities,
    startPoint: write.origin.point,
    opensAtAnchor: write.opensAtAnchor,
    title: write.title,
    updatedAt: DateTime.now(),
  );
  return (
    sketch: sketch,
    at: (sketchId: sketch.id, edgeId: sketch.edges.single.id),
  );
}

({StoredSketch sketch, StoredEdge edge})? _edgeOf(
  List<StoredSketch> sketches,
  Id<StoredSketch> sketchId,
  Id<StoredEdge> edgeId,
) {
  for (final sketch in sketches) {
    if (sketch.id != sketchId) continue;
    for (final edge in sketch.edges) {
      if (edge.id == edgeId) return (sketch: sketch, edge: edge);
    }
  }
  return null;
}
