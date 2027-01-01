import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/recent_trips_provider.dart';

void main() {
  test('cinq voyages récents au plus, même si l’appareil en avait gardé '
      'davantage', () async {
    SharedPreferences.setMockInitialValues({
      'recent_trips': jsonEncode([
        for (var i = 0; i < 20; i++) {'id': 't$i', 'title': 'Voyage $i'},
      ]),
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    List<String> ids() => [
      for (final trip in container.read(recentTripsProvider)) trip.id.value,
    ];

    ids();
    await pumpEventQueue();
    expect(ids(), ['t0', 't1', 't2', 't3', 't4']);

    container
        .read(recentTripsProvider.notifier)
        .remember(const TripId('neuf'), 'Neuf');
    expect(ids(), ['neuf', 't0', 't1', 't2', 't3']);
  });
}
