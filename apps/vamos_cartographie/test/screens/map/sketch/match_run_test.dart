import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tile_analysis/matching.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/magnet/match_run_io.dart';

void main() {
  /// [points] points loin de toute voie.
  MatchJob job(int points) => MatchJob(
    sketch: [
      for (var i = 0; i < points; i++) LatLng(45 + (i % 2) * 0.5, 5 + i * 1e-5),
    ],
    drawZoom: 14,
    mobility: MatchMobility.bike,
    tiles: const {},
  );

  test('le recalage tourne dans son isolate', () async {
    final result = await runMatch(job(2), Completer<void>().future);
    expect(result.stats.matchedLength, 0);
    expect(result.sections, hasLength(1));
  });

  test('arrêté, le calcul s\'interrompt tout de suite', () async {
    final stop = Completer<void>();
    final clock = Stopwatch()..start();
    // Des millions de points rééchantillonnés : plusieurs secondes.
    final run = runMatch(job(3000), stop.future);
    Timer(const Duration(milliseconds: 300), stop.complete);
    await expectLater(run, throwsStateError);
    expect(clock.elapsed, lessThan(const Duration(seconds: 2)));
  });
}
