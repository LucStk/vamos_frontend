import 'dart:math';

import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// [target] après qu'on y a fondu [source] : leurs lignes bout à bout, dans
/// le sens de [target], avec les portions de chacune. C'est la fusion qui
/// consomme un calque (l'assemblage, lui, ne fait que les référencer).
///
/// Si les deux bouts de l'un sont posés sur l'autre (à [toleranceM] mètres
/// près), il remplace la partie de l'autre entre ses bouts : c'est un détour
/// ou un raccourci, et le résultat garde le sens de celui qui le porte.
///
/// Null si l'un n'a pas une seule ligne, s'ils n'ont pas la même mobilité
/// (un calque n'en a qu'une), ou s'ils ne se touchent ni bout à bout ni par
/// les deux bouts de l'un : on n'invente rien entre eux.
StoredSketch? mergedInto(
  StoredSketch target,
  StoredSketch source, {
  double toleranceM = 30,
}) {
  if (target.edges.length != 1 || source.edges.length != 1) return null;
  if (target.mobility != source.mobility) return null;
  const distance = Distance();
  bool near(LatLng a, LatLng b) => distance(a, b) <= toleranceM;
  final t = _Line.of(target);
  final s = _Line.of(source);
  final _Line merged;
  final spliced = _spliced(t, s, toleranceM) ?? _spliced(s, t, toleranceM);
  if (spliced != null) {
    merged = spliced;
  } else if (near(t.points.last, s.points.first)) {
    merged = t.then(s);
  } else if (near(t.points.last, s.points.last)) {
    merged = t.then(s.reversed);
  } else if (near(t.points.first, s.points.last)) {
    merged = s.then(t);
  } else if (near(t.points.first, s.points.first)) {
    merged = s.reversed.then(t);
  } else {
    return null;
  }
  return target.withEdgeGeometry(
    target.edge,
    points: merged.points,
    sources: merged.sources,
    mobilities: merged.mobilities,
  );
}

/// Le premier de [layers] où tous les autres sont fondus, de proche en
/// proche, chacun au bout de ce qui est déjà fondu (voir [mergedInto]). Null
/// s'il y en a moins de deux, ou si l'un d'eux ne s'y fond pas.
StoredSketch? mergedAll(List<StoredSketch>? layers) {
  if (layers == null || layers.length < 2) return null;
  var merged = layers.first;
  final rest = layers.skip(1).toList();
  while (rest.isNotEmpty) {
    final current = merged;
    final next = rest
        .map((p) => (p, mergedInto(current, p)))
        .where((m) => m.$2 != null)
        .firstOrNull;
    if (next == null) return null;
    rest.remove(next.$1);
    merged = next.$2!;
  }
  return merged;
}

/// [host] où [inner], dont les deux bouts sont à moins de [toleranceM]
/// mètres de [host], remplace la partie de [host] entre ces bouts. Null si
/// un bout d'[inner] n'est pas sur [host].
_Line? _spliced(_Line host, _Line inner, double toleranceM) {
  final a = _onLine(host.points, inner.points.first, toleranceM);
  final b = _onLine(host.points, inner.points.last, toleranceM);
  if (a == null || b == null) return null;
  final (from, to, line) = a <= b ? (a, b, inner) : (b, a, inner.reversed);
  final last = host.points.length - 1;
  // Les sommets de [host] avant le premier bout, puis ceux après le second.
  return host
      .slice(0, from.floor())
      .append(line)
      .append(host.slice(to.floor() + 1, last));
}

/// Où [point] tombe sur [line], en sommets (2.5 : au milieu du troisième
/// segment). Null s'il en est à plus de [toleranceM] mètres.
double? _onLine(List<LatLng> line, LatLng point, double toleranceM) {
  const distance = Distance();
  double? best;
  var bestM = toleranceM;
  // Mètres approchés autour de [point], assez justes à cette échelle.
  final kx = cos(point.latitudeInRad);
  for (var i = 0; i < line.length - 1; i++) {
    final (a, b) = (line[i], line[i + 1]);
    final dx = (b.longitude - a.longitude) * kx;
    final dy = b.latitude - a.latitude;
    final px = (point.longitude - a.longitude) * kx;
    final py = point.latitude - a.latitude;
    final len = dx * dx + dy * dy;
    final f = len == 0 ? 0.0 : ((px * dx + py * dy) / len).clamp(0.0, 1.0);
    final m = distance(
      point,
      LatLng(
        a.latitude + f * (b.latitude - a.latitude),
        a.longitude + f * (b.longitude - a.longitude),
      ),
    );
    if (m <= bestM) {
      bestM = m;
      best = i + f;
    }
  }
  return best;
}

/// Une ligne de calque et ses portions, indexées sur ses sommets.
final class _Line {
  const _Line(this.points, this.sources, this.mobilities);

  factory _Line.of(StoredSketch plan) =>
      _Line(plan.line, plan.edge.sources, plan.edge.mobilities);

  final List<LatLng> points;
  final List<StoredSpan<GeometrySource>> sources;
  final List<StoredSpan<MobilityType>> mobilities;

  _Line get reversed => _Line(
    points.reversed.toList(),
    _reversedSpans(sources, points.length),
    _reversedSpans(mobilities, points.length),
  );

  /// Les sommets de [from] à [to] inclus, avec leurs portions. Vide si
  /// [to] < [from].
  _Line slice(int from, int to) {
    if (to < from) return const _Line([], [], []);
    return _Line(
      points.sublist(from, to + 1),
      _slicedSpans(sources, from, to),
      _slicedSpans(mobilities, from, to),
    );
  }

  /// [other] mis après celle-ci, un segment les reliant.
  _Line append(_Line other) {
    if (points.isEmpty) return other;
    if (other.points.isEmpty) return this;
    return _Line(
      [...points, ...other.points],
      _joined(sources, other.sources, points.length),
      _joined(mobilities, other.mobilities, points.length),
    );
  }

  /// [other] mis au bout : son premier sommet devient le dernier de celle-ci.
  _Line then(_Line other) {
    final shift = points.length - 1;
    return _Line(
      [...points, ...other.points.skip(1)],
      _joined(sources, other.sources, shift),
      _joined(mobilities, other.mobilities, shift),
    );
  }
}

List<StoredSpan<T>> _joined<T extends Object>(
  List<StoredSpan<T>> first,
  List<StoredSpan<T>> second,
  int shift,
) {
  final out = [...first];
  for (final s in second) {
    if (out.isNotEmpty && out.last.value == s.value) continue;
    out.add(StoredSpan(s.startIndex + shift, s.value));
  }
  return out;
}

/// Les portions des sommets [from] à [to], renumérotées depuis [from].
List<StoredSpan<T>> _slicedSpans<T extends Object>(
  List<StoredSpan<T>> spans,
  int from,
  int to,
) {
  final sorted = [...spans]
    ..sort((a, b) => a.startIndex.compareTo(b.startIndex));
  return [
    for (final (i, s) in sorted.indexed)
      if (s.startIndex <= to &&
          (i == sorted.length - 1 || sorted[i + 1].startIndex > from))
        StoredSpan(max(s.startIndex, from) - from, s.value),
  ];
}

/// Les portions d'une ligne de [count] sommets, parcourue à rebours : la
/// portion [a, b) devient [n - b, n - a).
List<StoredSpan<T>> _reversedSpans<T extends Object>(
  List<StoredSpan<T>> spans,
  int count,
) {
  final sorted = [...spans]
    ..sort((a, b) => a.startIndex.compareTo(b.startIndex));
  final n = count - 1;
  final bounds = [for (final s in sorted.skip(1)) s.startIndex, n];
  return [
    for (var i = sorted.length - 1; i >= 0; i--)
      StoredSpan(n - bounds[i], sorted[i].value),
  ];
}
