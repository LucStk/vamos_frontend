import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';

part 'my_trips_provider.g.dart';

/// Mes voyages, le dernier modifié d'abord : l'ordre du serveur. Relus à
/// chaque ouverture, puisqu'une modification les réordonne.
@riverpod
Future<List<Trip>> myTripsByUpdate(Ref ref) async {
  final result = await ref.watch(tripRepositoryProvider).getMeTripsSummary();
  return result.fold(
    (failure) => throw failure,
    (summaries) => [for (final summary in summaries) summary.trip],
  );
}
