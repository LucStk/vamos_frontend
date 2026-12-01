import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';

part 'pin_store.g.dart';

@Riverpod(keepAlive: true)
class PinStoreNotifier extends _$PinStoreNotifier {
  @override
  PinStore build(TripId tripId) => PinStore.initial();

  void emit(PinStore newStore) {
    state = newStore;
  }
}
