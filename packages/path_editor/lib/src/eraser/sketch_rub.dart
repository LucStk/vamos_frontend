import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/src/draft/draft_step.dart';
import 'package:path_editor/src/model/mobility_type.dart';
import 'package:path_editor/src/model/stored_sketch.dart';

/// Un coup de gomme sur les tracés gardés : ce qu'ils étaient, et ce qu'en
/// laisse le doigt jusqu'ici.
///
/// La carte montre [shown] pendant que le doigt frotte. Le disque n'est
/// écrit qu'au lever, par l'éditeur.
///
/// Immutable : chaque mutation rend une nouvelle instance.
final class SketchRub {
  const SketchRub._({
    required this.before,
    required this.shown,
    required Set<LatLng> rubbed,
    required List<(LatLng, WorldOffset)> targets,
    required this.last,
  }) : _rubbed = rubbed,
       _targets = targets;

  /// Un coup de gomme qui commence sur [sketches]. [toWorld] place leurs points
  /// dans le repère du doigt.
  factory SketchRub.over(
    List<StoredSketch> sketches,
    WorldOffset Function(LatLng point) toWorld,
  ) => SketchRub._(
    // Une copie : la liste reçue peut être celle d'un dépôt qui changera.
    before: List.unmodifiable(sketches),
    shown: List.unmodifiable(sketches),
    rubbed: const {},
    targets: [
      for (final sketch in sketches)
        for (final p in sketch.rubbablePoints) (p, toWorld(p)),
    ],
    last: null,
  );

  /// Les tracés quand le doigt s'est posé.
  final List<StoredSketch> before;

  /// Les tracés tels que le doigt les laisse.
  final List<StoredSketch> shown;

  /// Le doigt est encore posé, ici. Null une fois levé.
  final WorldOffset? last;

  final Set<LatLng> _rubbed;

  /// Les points que la gomme peut encore emporter, et où ils sont.
  final List<(LatLng, WorldOffset)> _targets;

  /// Le doigt a emporté quelque chose.
  bool get changed => _rubbed.isNotEmpty;

  /// Le doigt va jusqu'à [point] : tout ce qui est à moins de [radius] du
  /// chemin parcouru depuis [last] s'en va.
  SketchRub rubbedTo(WorldOffset point, {required double radius}) {
    final from = (last ?? point).value;
    final to = point.value;
    final hit = <LatLng>{};
    for (final (p, at) in _targets) {
      if (_distance(at.value, from, to) <= radius) hit.add(p);
    }
    if (hit.isEmpty) {
      return SketchRub._(
        before: before,
        shown: shown,
        rubbed: _rubbed,
        targets: _targets,
        last: point,
      );
    }

    final rubbed = {..._rubbed, ...hit};
    return SketchRub._(
      before: before,
      shown: [for (final sketch in before) ?sketch.rubbedOut(rubbed.contains)],
      rubbed: rubbed,
      targets: [
        for (final t in _targets)
          if (!hit.contains(t.$1)) t,
      ],
      last: point,
    );
  }

  /// Le doigt se lève : ce qui est montré reste montré.
  SketchRub lifted() => SketchRub._(
    before: before,
    shown: shown,
    rubbed: _rubbed,
    targets: _targets,
    last: null,
  );
}

/// Distance de [p] au segment [a]–[b].
double _distance(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final length2 = ab.dx * ab.dx + ab.dy * ab.dy;
  if (length2 == 0) return (p - a).distance;
  final ap = p - a;
  final t = ((ap.dx * ab.dx + ap.dy * ab.dy) / length2).clamp(0.0, 1.0);
  return (p - (a + ab * t)).distance;
}

/// Un segment droit qu'un coup de gomme a laissé en recousant un trou : du
/// sommet [vertex] au suivant, sur la polyligne de l'arête [edgeId] du tracé
/// [sketchId]. [from] et [to] sont ses deux bouts, [mobility] celle de la
/// portion qu'il recoud.
final class RubSeam {
  const RubSeam({
    required this.sketchId,
    required this.edgeId,
    required this.vertex,
    required this.from,
    required this.to,
    required this.mobility,
  });

  final Id<StoredSketch> sketchId;
  final Id<StoredEdge> edgeId;
  final int vertex;
  final LatLng from;
  final LatLng to;
  final MobilityType mobility;
}

/// Les segments de [after] qui n'étaient pas dans [before] : ceux que la
/// gomme a tirés pour recoudre ce qu'elle a emporté.
///
/// Comparés point à point, d'une arête à l'autre du même tracé : une fourche
/// disparue fusionne deux arêtes, sans que leurs segments soient neufs. Un
/// bout ancré à la route n'a pas de point ici : ses segments sont laissés.
List<RubSeam> seamsBetween(
  List<StoredSketch> before,
  List<StoredSketch> after,
) {
  List<LatLng?> line(StoredSketch sketch, StoredEdge e) => [
    sketch.node(e.from).point,
    ...e.points,
    sketch.node(e.to).point,
  ];

  final seams = <RubSeam>[];
  for (final sketch in after) {
    final old = before.where((p) => p.id == sketch.id).firstOrNull;
    if (old == null) continue;
    final known = <(LatLng?, LatLng?)>{};
    for (final e in old.edges) {
      final l = line(old, e);
      for (var i = 0; i + 1 < l.length; i++) {
        known
          ..add((l[i], l[i + 1]))
          ..add((l[i + 1], l[i]));
      }
    }
    for (final e in sketch.edges) {
      final l = line(sketch, e);
      for (var i = 0; i + 1 < l.length; i++) {
        final (a, b) = (l[i], l[i + 1]);
        if (a == null || b == null || known.contains((a, b))) continue;
        seams.add(
          RubSeam(
            sketchId: sketch.id,
            edgeId: e.id,
            vertex: i,
            from: a,
            to: b,
            mobility: e.mobilities
                .lastWhere(
                  (s) => s.startIndex <= i,
                  orElse: () => e.mobilities.isEmpty
                      ? const StoredSpan(0, kDefaultMobility)
                      : e.mobilities.first,
                )
                .value,
          ),
        );
      }
    }
  }
  return seams;
}
