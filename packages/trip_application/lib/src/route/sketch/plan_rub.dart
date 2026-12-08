import 'dart:ui';

import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un coup de gomme sur les plans gardés : ce qu'ils étaient, et ce qu'en
/// laisse le doigt jusqu'ici.
///
/// La carte montre [shown] pendant que le doigt frotte. Le disque n'est
/// écrit qu'au lever, par l'éditeur.
///
/// Immutable : chaque mutation rend une nouvelle instance.
final class PlanRub {
  const PlanRub._({
    required this.before,
    required this.shown,
    required Set<LatLng> rubbed,
    required List<(LatLng, WorldOffset)> targets,
    required this.last,
  }) : _rubbed = rubbed,
       _targets = targets;

  /// Un coup de gomme qui commence sur [plans]. [toWorld] place leurs points
  /// dans le repère du doigt.
  factory PlanRub.over(
    List<StoredSketch> plans,
    WorldOffset Function(LatLng point) toWorld,
  ) => PlanRub._(
    // Une copie : la liste reçue peut être celle d'un dépôt qui changera.
    before: List.unmodifiable(plans),
    shown: List.unmodifiable(plans),
    rubbed: const {},
    targets: [
      for (final plan in plans)
        for (final p in plan.rubbablePoints) (p, toWorld(p)),
    ],
    last: null,
  );

  /// Les plans quand le doigt s'est posé.
  final List<StoredSketch> before;

  /// Les plans tels que le doigt les laisse.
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
  PlanRub rubbedTo(WorldOffset point, {required double radius}) {
    final from = (last ?? point).value;
    final to = point.value;
    final hit = <LatLng>{};
    for (final (p, at) in _targets) {
      if (_distance(at.value, from, to) <= radius) hit.add(p);
    }
    if (hit.isEmpty) {
      return PlanRub._(
        before: before,
        shown: shown,
        rubbed: _rubbed,
        targets: _targets,
        last: point,
      );
    }

    final rubbed = {..._rubbed, ...hit};
    return PlanRub._(
      before: before,
      shown: [
        for (final plan in before) ?plan.rubbedOut(rubbed.contains),
      ],
      rubbed: rubbed,
      targets: [
        for (final t in _targets)
          if (!hit.contains(t.$1)) t,
      ],
      last: point,
    );
  }

  /// Le doigt se lève : ce qui est montré reste montré.
  PlanRub lifted() => PlanRub._(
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
