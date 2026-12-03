import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/route_anchor.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// L'arête qu'une session d'édition est en train d'écrire.
///
/// Null tant que la session n'a rien gardé : son premier enregistrement lui en
/// donnera une.
typedef SketchTarget = ({Id<StoredSketch> planId, Id<StoredEdge> edgeId});

/// D'où part un tracé.
sealed class SketchOrigin {
  const SketchOrigin({required this.point});

  /// Où l'ancre est. Le tracé en part, donc ce point ouvre sa polyligne.
  final LatLng point;
}

/// D'un endroit de la route : le tracé pourra être ajouté au voyage.
final class RouteOrigin extends SketchOrigin {
  const RouteOrigin(this.anchor, {required super.point});

  final RouteAnchor anchor;
}

/// D'un sommet d'une arête de plan : le tracé est une branche, et son
/// enregistrement coupera l'arête dont il part.
final class ForkOrigin extends SketchOrigin {
  const ForkOrigin({
    required this.planId,
    required this.edgeId,
    required this.vertex,
    required super.point,
  });

  final Id<StoredSketch> planId;
  final Id<StoredEdge> edgeId;
  final int vertex;
}

/// D'un nœud d'un plan : la branche y est déjà accrochée, et on la reprend.
///
/// Rien à fourcher, donc : son enregistrement réécrit son arête, que le
/// tracé retrouve par sa cible.
final class NodeOrigin extends SketchOrigin {
  const NodeOrigin({
    required this.planId,
    required this.nodeId,
    required super.point,
  });

  final Id<StoredSketch> planId;
  final Id<StoredNode> nodeId;
}

/// Ce qu'une session d'édition veut garder.
///
/// [points] et les deux calques sont dans le repère du tampon d'édition :
/// l'ancre n'en fait pas partie, sauf si le tracé s'ouvre sur elle
/// ([opensAtAnchor]). C'est [line] et les deux getters qui les ramènent au
/// repère d'une arête — un seul endroit sait ce décalage.
final class SketchWrite {
  const SketchWrite({
    required this.origin,
    required this.points,
    required this.sources,
    required this.mobilities,
    this.end,
    this.opensAtAnchor = false,
    this.target,
    this.title,
  });

  final SketchOrigin origin;
  final List<LatLng> points;
  final List<StoredSpan<GeometrySource>> sources;
  final List<StoredSpan<MobilityType>> mobilities;

  /// Là où le tracé se rattache à la route, s'il le fait.
  final RouteAnchor? end;

  final bool opensAtAnchor;

  /// Où la session a déjà écrit, s'il y a lieu.
  final SketchTarget? target;

  final String? title;

  /// La polyligne de l'arête : l'ancre, puis ce qui a été dessiné.
  List<LatLng> get line =>
      opensAtAnchor ? points : [origin.point, ...points];

  List<StoredSpan<GeometrySource>> get edgeSources =>
      spansFromDraft(sources, opensAtAnchor: opensAtAnchor);

  List<StoredSpan<MobilityType>> get edgeMobilities =>
      spansFromDraft(mobilities, opensAtAnchor: opensAtAnchor);
}

/// Le plan à garder pour [write], et l'arête où la session vit désormais.
///
/// Seul endroit qui décide entre les trois façons d'écrire un tracé :
///
/// - la session a déjà écrit quelque part → on remplace la géométrie de cette
///   arête, sans toucher au reste du plan ;
/// - elle part de la route → un plan neuf, d'une seule arête, sous
///   [newPlanId] ;
/// - elle part d'un tracé → on coupe l'arête dont elle part et on l'y
///   accroche.
///
/// [plans] sont ceux déjà gardés pour le voyage. Si la cible a disparu entre
/// deux gestes — le plan effacé ailleurs — le tracé repart dans un plan neuf
/// plutôt que d'être perdu.
({StoredSketch plan, SketchTarget at}) writeSketch({
  required List<StoredSketch> plans,
  required SketchWrite write,
  required Id<StoredSketch> newPlanId,
}) {
  final target = write.target;
  if (target != null) {
    final found = _edgeOf(plans, target.planId, target.edgeId);
    if (found != null) {
      return (
        plan: found.plan.withEdgeGeometry(
          found.edge,
          points: write.line,
          sources: write.edgeSources,
          mobilities: write.edgeMobilities,
          end: write.end,
          opensAtAnchor: write.opensAtAnchor,
        ),
        at: target,
      );
    }
  }

  return switch (write.origin) {
    RouteOrigin(:final anchor) => _asNewPlan(write, anchor, newPlanId),
    ForkOrigin origin => _asBranch(plans, write, origin),
    // Une branche reprise dont l'arête a disparu entre-temps : il n'y a plus
    // rien où l'accrocher, et refourcher n'aurait pas de sens.
    NodeOrigin() => throw const FormatException(
      'branche reprise sans son arête',
    ),
  };
}

/// Un plan neuf, d'une seule arête.
({StoredSketch plan, SketchTarget at}) _asNewPlan(
  SketchWrite write,
  RouteAnchor anchor,
  Id<StoredSketch> newPlanId,
) {
  final plan = StoredSketch.singleEdge(
    id: newPlanId,
    // Le repère du tampon : `singleEdge` fait le décalage lui-même.
    points: write.points,
    sources: write.sources,
    mobilities: write.mobilities,
    start: anchor,
    startPoint: write.origin.point,
    opensAtAnchor: write.opensAtAnchor,
    end: write.end,
    title: write.title,
    updatedAt: DateTime.now(),
  );
  return (plan: plan, at: (planId: plan.id, edgeId: plan.edges.single.id));
}

/// Une branche accrochée au tracé dont elle part.
({StoredSketch plan, SketchTarget at}) _asBranch(
  List<StoredSketch> plans,
  SketchWrite write,
  ForkOrigin origin,
) {
  final found = _edgeOf(plans, origin.planId, origin.edgeId);
  if (found == null) {
    // Sans l'arête dont elle part, une branche n'est rien : elle n'a pas
    // d'ancre de route par où exister seule.
    throw FormatException(
      'branche sans son arête : ${origin.edgeId.value} a disparu',
    );
  }
  final forked = found.plan.forkedAt(
    found.edge,
    origin.vertex,
    points: write.line,
    sources: write.edgeSources,
    mobilities: write.edgeMobilities,
    end: write.end,
    title: write.title,
  );
  return (
    plan: forked.plan,
    at: (planId: forked.plan.id, edgeId: forked.branch),
  );
}

({StoredSketch plan, StoredEdge edge})? _edgeOf(
  List<StoredSketch> plans,
  Id<StoredSketch> planId,
  Id<StoredEdge> edgeId,
) {
  for (final plan in plans) {
    if (plan.id != planId) continue;
    for (final edge in plan.edges) {
      if (edge.id == edgeId) return (plan: plan, edge: edge);
    }
  }
  return null;
}
