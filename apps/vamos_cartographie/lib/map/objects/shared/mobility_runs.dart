import 'package:trip_application/trip_application.dart';

/// Les portions d'une polyligne, coupées à chaque changement de mobilité.
///
/// Une portion court jusqu'au début de la suivante : chaque borne est une
/// coupure, comme pour l'aperçu d'itinéraire. Les deux tracés s'en servent —
/// celui du disque (indexé sur ses points) et celui en cours de dessin — pour
/// qu'une portion à vélo ne se confonde pas avec la suivante en train.
///
/// Vide si la ligne n'a pas de segment, ou si aucune portion ne la couvre.
Iterable<(List<T>, MobilityType)> mobilityRuns<T>(
  List<T> line,
  List<(int, MobilityType)> spans,
) {
  if (line.length < 2 || spans.isEmpty) return const [];

  final last = line.length - 1;
  final cuts = {0, last, for (final (at, _) in spans) at}
      .where((i) => i >= 0 && i <= last)
      .toList()
    ..sort();

  return [
    for (var i = 0; i < cuts.length - 1; i++)
      (line.sublist(cuts[i], cuts[i + 1] + 1), _mobilityAt(spans, cuts[i])),
  ];
}

/// La mobilité qui couvre [index] : la dernière portion commencée avant lui.
MobilityType _mobilityAt(List<(int, MobilityType)> spans, int index) {
  var value = spans.first.$2;
  for (final (at, mobility) in spans) {
    if (at > index) break;
    value = mobility;
  }
  return value;
}
