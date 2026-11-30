// modes/trip_editor/sketch/sketch_trace.dart
import 'dart:ui';

import 'package:domain_core/domain_core.dart';

import 'package:map_engine/src/domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:map_engine/src/mode_engine/slots.dart';
part 'sketch_trace.freezed.dart';

const sketchTraceSlot = Slot<SketchTrace>('sketchTrace');

/// Tracé à main levée en cours de saisie, destiné à `editRoute`.
///
/// - [startPoint] : position initiale du crayon, toujours présente.
/// - [startAnchor] : ancre de départ éventuelle.
/// - [endAnchor] : ancre d'arrivée éventuelle.
/// - [points] : points dessinés, dans l'ordre, sans les ancres.
/// - [mobilityType] : `null` signifie hériter de la section raccordée,
///   en priorité celle de départ, puis celle d'arrivée.
///   Pour la première route du trajet, la mobilité est obligatoire.

typedef SketchAnchor = HitObject<RouteElements>;

@freezed
abstract class SketchTrace with _$SketchTrace {
  const SketchTrace._();

  const factory SketchTrace({
    required SketchAnchor startAnchor,
    SketchAnchor? endAnchor,
    @Default([]) List<WorldOffset> points,
    @Default(Offset.zero) Offset grabOffset,
  }) = _SketchTrace;

  /// Dernier point effectivement dessiné.
  WorldOffset? get last => points.isEmpty ? null : points.last;

  /// Pointe du crayon : dernier point dessiné, ancre de départ,
  /// ou position initiale si le tracé est libre.
  WorldOffset get tip => last ?? startAnchor.point;

  /// Le tracé contient au moins un segment à envoyer. Partir de l'origine
  /// d'un voyage sans route met l'origine elle-même dans [points] : seule,
  /// elle ne fait pas un segment.
  bool get hasSegment => switch (points.length) {
    0 => false,
    1 => points.first.value != startAnchor.point.value,
    _ => true,
  };

  bool get isCut => points.isEmpty && (endAnchor != null);

  /// Indique si le tracé peut être envoyé au serveur.
  ///
  /// Une première route nécessite des points et une mobilité.
  /// Un tracé raccordé nécessite des points ou deux ancres.
  /// Les coupes sont exclues.
  bool get canSubmit {
    return points.isNotEmpty || endAnchor != null;
  }

  /// Mémorise la position du pointeur relativement à la pointe du crayon.
  SketchTrace grabbedAt(WorldOffset pointer) =>
      copyWith(grabOffset: pointer.value - tip.value);

  /// Ajoute un point en tenant compte du décalage de saisie.
  SketchTrace add(WorldOffset pointer) =>
      copyWith(points: [...points, WorldOffset(pointer.value - grabOffset)]);

  /// Rattache l'arrivée du tracé à une ancre.
  SketchTrace endingAt(SketchAnchor? hit) {
    return copyWith(endAnchor: hit);
  }

  /// Détache l'arrivée du tracé de la route.
  SketchTrace detached() => copyWith(endAnchor: null);

  /// Remplace le dessin par [path] (le tracé recalé sur les voies), en
  /// gardant les ancres et, s'il ouvre le tracé, le point de départ.
  SketchTrace snappedTo(List<WorldOffset> path) => copyWith(
    points: [
      if (points.isNotEmpty && points.first.value == startAnchor.point.value)
        startAnchor.point,
      ...path,
    ],
  );
}
