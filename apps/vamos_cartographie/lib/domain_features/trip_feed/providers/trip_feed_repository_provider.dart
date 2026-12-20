import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/injection/client_provider.dart';
import 'package:vamos_cartographie/domain_features/trip_feed/data/trip_feed_repository_impl.dart';
import 'package:discovery_application/discovery_application.dart';

part 'trip_feed_repository_provider.g.dart';

@Riverpod(keepAlive: true)
TripFeedRepository tripFeedRepository(Ref ref) {
  return TripFeedRepositoryImpl(ref.watch(clientProvider));
}
