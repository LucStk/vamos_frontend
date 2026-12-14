import 'package:latlong2/latlong.dart';
import 'package:trip_application/src/route/domain/mobility_types.dart';
import 'package:trip_application/src/route/domain/spans/edit_span.dart';
import 'package:trip_application/src/route/sketch/stored_sketch.dart';

/// [target] après qu'on y a fondu [source] : leurs lignes bout à bout, dans
/// le sens de [target], avec les portions de chacune. C'est la fusion qui
/// consomme un calque (l'assemblage, lui, ne fait que les référencer).
///
/// Null si l'un n'a pas une seule ligne, s'ils n'ont pas la même mobilité
/// (un calque n'en a qu'une), ou s'ils ne se touchent pas bout à bout (à
/// [toleranceM] mètres près) : on n'invente rien entre eux.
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
  if (near(t.points.last, s.points.first)) {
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
