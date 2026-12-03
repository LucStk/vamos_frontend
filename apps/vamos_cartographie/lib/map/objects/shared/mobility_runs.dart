import 'package:trip_application/trip_application.dart';

/// Les portions d'une polyligne, coupées à chaque changement de mobilité **ou**
/// de provenance.
///
/// Un trait recalé sur une voie ne se dessine pas comme un trait à main levée,
/// même dans la même mobilité : les deux calques coupent donc ensemble.
Iterable<(List<T>, MobilityType, GeometrySource)> styledRuns<T>(
  List<T> line,
  List<(int, MobilityType)> mobilities,
  List<(int, GeometrySource)> sources,
) {
  if (line.length < 2 || mobilities.isEmpty || sources.isEmpty) {
    return const [];
  }

  final last = line.length - 1;
  final cuts =
      {
            0,
            last,
            for (final (at, _) in mobilities) at,
            for (final (at, _) in sources) at,
          }
          .where((i) => i >= 0 && i <= last)
          .toList()
        ..sort();

  return [
    for (var i = 0; i < cuts.length - 1; i++)
      (
        line.sublist(cuts[i], cuts[i + 1] + 1),
        spanValueAt(mobilities, cuts[i]),
        spanValueAt(sources, cuts[i]),
      ),
  ];
}

/// La mobilité qui couvre [index] : la dernière portion commencée avant lui.
MobilityType mobilityAt(List<(int, MobilityType)> spans, int index) =>
    spanValueAt(spans, index);

/// La valeur qui couvre [index] : la dernière portion commencée avant lui.
V spanValueAt<V>(List<(int, V)> spans, int index) {
  var value = spans.first.$2;
  for (final (at, v) in spans) {
    if (at > index) break;
    value = v;
  }
  return value;
}
