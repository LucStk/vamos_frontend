import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// Un calque parcouru par la route, dans son sens ou à rebours.
final class RoutePiece {
  const RoutePiece(this.layer, {this.reversed = false});

  final String layer;
  final bool reversed;

  @override
  bool operator ==(Object other) =>
      other is RoutePiece && other.layer == layer && other.reversed == reversed;

  @override
  int get hashCode => Object.hash(layer, reversed);
}

/// La fin de la route : sur le morceau [piece], au point [point], à la
/// fraction [along] (0 → 1) de la longueur de ce morceau.
final class RouteCursor {
  const RouteCursor(this.piece, this.point, this.along);

  final int piece;
  final LatLng point;
  final double along;

  @override
  bool operator ==(Object other) =>
      other is RouteCursor &&
      other.piece == piece &&
      other.point == point &&
      other.along == along;

  @override
  int get hashCode => Object.hash(piece, point, along);
}

/// La route telle que les calques la donnent : sa géométrie et ses portions
/// de mobilité, comme le serveur la calcule.
typedef DerivedRoute = ({
  List<LatLng> geometry,
  List<({int startIndex, MobilityType mobility})> mobilities,
});

/// Ce dont la route légitime est faite : les calques qu'elle a parcourus,
/// chacun dans son sens, et le curseur posé sur le dernier.
///
/// Le serveur la garde et en déduit la géométrie de la route chaque fois
/// qu'un de ces calques change. Le client fait le même calcul ([resolved],
/// [derive]) pour montrer la route tout de suite, avant que le serveur ne
/// réponde. Mêmes règles que `trip.route.domain.route_cursor` au serveur :
///
/// - le calque du curseur existe toujours : le curseur se projette sur sa
///   nouvelle ligne (en cas de boucle, au plus près de son ancienne position
///   le long du calque) ;
/// - il a disparu : le curseur recule au bout du dernier morceau restant
///   avant lui ; s'il n'en reste aucun, plus de route ;
/// - un morceau disparu avant le curseur sort de la chaîne, ses voisins se
///   recousent par un segment droit.
final class RouteSource {
  const RouteSource({required this.pieces, required this.cursor});

  final List<RoutePiece> pieces;
  final RouteCursor cursor;

  /// Les ids des calques parcourus, dans l'ordre.
  List<String> get layers => [for (final p in pieces) p.layer];

  /// La route passe par le calque [layer] : le retoucher la change.
  bool uses(String layer) => pieces.any((p) => p.layer == layer);

  /// Lit le JSON du serveur (`Trip.routeSource`). Null s'il est absent ou
  /// illisible : la route ne garde alors pas ses calques en référence.
  static RouteSource? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final rawPieces = raw['pieces'];
    final cursor = raw['cursor'];
    if (rawPieces is! List || cursor is! Map) return null;
    final point = cursor['point'];
    final piece = cursor['piece'];
    final along = cursor['along'];
    if (point is! Map ||
        point['lat'] is! num ||
        point['lng'] is! num ||
        piece is! int ||
        along is! num) {
      return null;
    }
    final pieces = <RoutePiece>[];
    for (final p in rawPieces) {
      if (p is! Map || p['layer'] is! String) return null;
      pieces.add(
        RoutePiece(p['layer'] as String, reversed: p['reversed'] == true),
      );
    }
    if (piece < 0 || piece >= pieces.length) return null;
    return RouteSource(
      pieces: List.unmodifiable(pieces),
      cursor: RouteCursor(
        piece,
        LatLng(
          (point['lat'] as num).toDouble(),
          (point['lng'] as num).toDouble(),
        ),
        along.toDouble(),
      ),
    );
  }

  /// Le curseur et les morceaux après une retouche des calques [plans]. Null
  /// s'il ne reste rien de la route.
  RouteSource? resolved(List<StoredSketch> plans) {
    final byId = {for (final p in plans) p.id.value: p};
    List<LatLng>? lineOf(RoutePiece piece) {
      final line = _lineOf(byId[piece.layer], piece.reversed);
      return line == null || line.length < 2 ? null : line;
    }

    final k = cursor.piece;
    final before = [
      for (final p in pieces.take(k))
        if (lineOf(p) != null) p,
    ];
    final current = k < pieces.length ? pieces[k] : null;
    final line = current == null ? null : lineOf(current);
    if (current != null && line != null) {
      final at = _locate(line, cursor.point, cursor.along);
      return RouteSource(
        pieces: [...before, current],
        cursor: RouteCursor(before.length, at.point, at.along),
      );
    }
    if (before.isEmpty) return null;
    return RouteSource(
      pieces: before,
      cursor: RouteCursor(before.length - 1, lineOf(before.last)!.last, 1),
    );
  }

  /// La route que donnent les calques [plans] : les morceaux bout à bout, le
  /// dernier coupé au curseur. Null s'il ne reste rien, ou si un morceau
  /// manque (appeler [resolved] d'abord).
  DerivedRoute? derive(List<StoredSketch> plans) {
    final byId = {for (final p in plans) p.id.value: p};
    final geometry = <LatLng>[];
    final mobilities = <({int startIndex, MobilityType mobility})>[];

    void append(List<LatLng> line, List<StoredSpan<MobilityType>> spans) {
      // Comme `SpannedLine.then` au serveur : le premier sommet du suivant
      // est remplacé par le dernier du précédent.
      final shift = geometry.isEmpty ? 0 : geometry.length - 1;
      geometry.addAll(geometry.isEmpty ? line : line.skip(1));
      for (final s in spans) {
        if (mobilities.isNotEmpty && mobilities.last.mobility == s.value) {
          continue;
        }
        mobilities.add((startIndex: s.startIndex + shift, mobility: s.value));
      }
    }

    for (final (i, piece) in pieces.take(cursor.piece + 1).indexed) {
      final plan = byId[piece.layer];
      final line = _lineOf(plan, piece.reversed);
      if (plan == null || line == null || line.length < 2) return null;
      final spans = _spansOf(plan, piece.reversed, line.length);
      if (i < cursor.piece) {
        append(line, spans);
        continue;
      }
      final cut = _cut(line, _locate(line, cursor.point, cursor.along));
      if (cut == null) continue;
      append(cut, [
        for (final s in spans)
          if (s.startIndex < cut.length - 1) s,
      ]);
    }
    if (geometry.length < 2) return null;
    return (geometry: geometry, mobilities: mobilities);
  }

  @override
  bool operator ==(Object other) =>
      other is RouteSource &&
      other.cursor == cursor &&
      other.pieces.length == pieces.length &&
      Iterable<int>.generate(
        pieces.length,
      ).every((i) => other.pieces[i] == pieces[i]);

  @override
  int get hashCode => Object.hash(cursor, Object.hashAll(pieces));
}

List<LatLng>? _lineOf(StoredSketch? plan, bool reversed) {
  if (plan == null || plan.edges.length != 1) return null;
  final line = plan.line;
  return reversed ? line.reversed.toList() : line;
}

/// Les portions de mobilité du calque, dans le sens du morceau.
List<StoredSpan<MobilityType>> _spansOf(
  StoredSketch plan,
  bool reversed,
  int count,
) {
  final spans = [...plan.edge.mobilities]
    ..sort((a, b) => a.startIndex.compareTo(b.startIndex));
  if (!reversed) return spans;
  final n = count - 1;
  // La portion [a, b) devient [n - b, n - a).
  final bounds = [for (final s in spans.skip(1)) s.startIndex, n];
  return [
    for (var i = spans.length - 1; i >= 0; i--)
      StoredSpan(n - bounds[i], spans[i].value),
  ];
}

/// ≈ 50 m : deux passages de la ligne aussi proches l'un que l'autre du
/// curseur ; sa position le long du calque départage.
const _tieDistance = 4.5e-4;

typedef _At = ({int edge, double offset, LatLng point, double along});

/// [point] projeté sur [line] (à plat, à l'échelle de la latitude).
_At _locate(List<LatLng> line, LatLng point, double along) {
  final lengths = [
    for (var i = 0; i + 1 < line.length; i++) _planar(line[i], line[i + 1]),
  ];
  final total = lengths.fold<double>(0, (a, b) => a + b);
  final candidates = <(double, _At)>[];
  var walked = 0.0;
  for (var i = 0; i < lengths.length; i++) {
    final (t, d) = _project(point, line[i], line[i + 1]);
    final a = line[i];
    final b = line[i + 1];
    final p = LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );
    final f = total > 0 ? (walked + lengths[i] * t) / total : 0.0;
    candidates.add((d, (edge: i, offset: t, point: p, along: f)));
    walked += lengths[i];
  }
  final best = candidates.map((c) => c.$1).reduce(math.min);
  final ties = [
    for (final (d, at) in candidates)
      if (d <= best + _tieDistance) at,
  ];
  return ties.reduce(
    (a, b) => (a.along - along).abs() <= (b.along - along).abs() ? a : b,
  );
}

/// [line] de son départ jusqu'à [at] ; null s'il est au départ.
List<LatLng>? _cut(List<LatLng> line, _At at) {
  if (at.offset >= 1) return line.sublist(0, at.edge + 2);
  if (at.offset <= 0) return at.edge > 0 ? line.sublist(0, at.edge + 1) : null;
  return [...line.sublist(0, at.edge + 1), at.point];
}

double _planar(LatLng a, LatLng b) {
  final k = math.cos((a.latitude + b.latitude) / 2 * math.pi / 180);
  final dx = (b.longitude - a.longitude) * k;
  final dy = b.latitude - a.latitude;
  return math.sqrt(dx * dx + dy * dy);
}

/// Position (0 → 1) et distance de [p] projeté sur le segment [a]–[b].
(double, double) _project(LatLng p, LatLng a, LatLng b) {
  final k = math.cos((a.latitude + b.latitude) / 2 * math.pi / 180);
  final dx = (b.longitude - a.longitude) * k;
  final dy = b.latitude - a.latitude;
  final px = (p.longitude - a.longitude) * k;
  final py = p.latitude - a.latitude;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) return (0, math.sqrt(px * px + py * py));
  final t = ((px * dx + py * dy) / len2).clamp(0.0, 1.0);
  final ex = px - t * dx;
  final ey = py - t * dy;
  return (t, math.sqrt(ex * ex + ey * ey));
}
