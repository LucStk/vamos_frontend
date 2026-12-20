import 'package:discovery_application/discovery_application.dart';
import 'package:riverpod/riverpod.dart';
import 'package:vamos_cartographie/data/discovery/discovery/discovery_repository_impl.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_store.dart';

/// La découverte des voyages des autres (`discovery_application`).
final discoveryRepositoryProvider = Provider<DiscoveryRepository>(
  (ref) => DiscoveryRepositoryImpl(ref.watch(tripRemoteDatasourceProvider)),
);
