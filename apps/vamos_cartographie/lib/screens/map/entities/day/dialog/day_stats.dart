import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/day/providers/day_providers.dart';
import 'package:vamos_cartographie/screens/map/entities/day/sheet_pages/run_stats.dart';
import 'package:path_editor/path_editor.dart';

/// La distance d'un jour, et ce qu'on y fait avec chaque mobilité.
typedef DayStats = ({
  double distanceM,
  List<({MobilityType mobility, double distanceM})> byMobility,
});

/// Calcule les chiffres du jour [endsAt] depuis ses morceaux, la plus
/// présente des mobilités d'abord. Vide si le jour n'a pas de géométrie.
DayStats watchDayStats(WidgetRef ref, TripId tripId, WaypointId? endsAt) {
  final runs = ref.watch(dayRunsProvider(tripId, endsAt))?.runs ?? const [];
  final perMobility = <MobilityType, double>{};
  var total = 0.0;
  for (final run in runs) {
    final stats = watchRunStats(ref, (
      tripId: tripId,
      endsAt: endsAt,
      spanId: run.mobilityId,
    ));
    if (stats == null) continue;
    total += stats.distanceM;
    perMobility.update(
      stats.mobility,
      (d) => d + stats.distanceM,
      ifAbsent: () => stats.distanceM,
    );
  }
  final byMobility = [
    for (final e in perMobility.entries) (mobility: e.key, distanceM: e.value),
  ]..sort((a, b) => b.distanceM.compareTo(a.distanceM));
  return (distanceM: total, byMobility: byMobility);
}
