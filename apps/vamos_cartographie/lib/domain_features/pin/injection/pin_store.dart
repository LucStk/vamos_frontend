import 'package:domain_core/domain_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/core/injection/error_logger.dart';
import 'package:vamos_cartographie/core/injection/mutation_queue_provider.dart';
import 'package:vamos_cartographie/domain_features/pin/data/pin_remote_datasource.dart';
import 'package:vamos_cartographie/domain_features/pin/data/pin_repository_impl.dart';

part 'pin_store.g.dart';

@Riverpod(keepAlive: true)
PinRemoteDatasource pinRemoteDatasource(Ref ref) {
  return PinRemoteDatasource(ref.watch(clientProvider));
}

@Riverpod(keepAlive: true)
PinRepository pinRepository(Ref ref) {
  return PinRepositoryImpl(ref.watch(pinRemoteDatasourceProvider));
}

@Riverpod(keepAlive: true)
class PinStoreNotifier extends _$PinStoreNotifier
    with OptimisticRunner<PinStore>, PinEditor {
  @override
  PinStore build(TripId tripId) => PinStore.initial();

  @override
  PinRepository get pinRepo => ref.read(pinRepositoryProvider);

  @override
  MutationQueue get mutationQueue => ref.read(mutationQueueProvider);

  @override
  ErrorLogger? get errorLogger => ref.read(errorLoggerProvider);

  void emit(PinStore newStore) {
    state = newStore;
  }
}
