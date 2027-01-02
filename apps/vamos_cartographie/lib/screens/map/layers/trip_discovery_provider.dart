import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:domain_core/domain_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/account/user_profile/user_profile.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/search_layers.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:vamos_cartographie/data/discovery/discovery/discovery_repository_provider.dart';

part 'trip_discovery_provider.g.dart';

/// Filtres de découverte choisis par l'utilisateur.
@Riverpod(keepAlive: true)
class TripDiscoveryFiltersNotifier extends _$TripDiscoveryFiltersNotifier {
  @override
  TripDiscoveryFilters build() => TripDiscoveryFilters.none;

  void set(TripDiscoveryFilters filters) => state = filters;
}

/// Les voyages des utilisateurs sont-ils montrés sur la carte ? Non au
/// départ : c'est la recherche qui les demande.
@Riverpod(keepAlive: true)
class TripsShown extends _$TripsShown {
  @override
  bool build() => false;

  void set(bool shown) => state = shown;
}

/// La découverte des voyages sur la carte, montée.
///
/// Tout ce qu'elle fait est dans `MapDiscovery` (`discovery_application`) :
/// ici, elle suit la caméra et lui dit, à chaque arrêt du geste, ce que la
/// carte montre.
///
/// Seulement si on les a demandés ([TripsShown]), et là où la carte dessine ces
/// voyages ([searchLayersActiveProvider]) : ailleurs (un voyage ouvert en
/// lecture), suivre la caméra ferait une requête au serveur à chaque pan ou
/// zoom, pour rien.
@Riverpod(keepAlive: true)
class TripDiscovery extends _$TripDiscovery with MapDiscovery {
  static const _debounce = Duration(milliseconds: 250);

  Timer? _timer;

  @override
  TripDiscoveryState build() {
    final camera = ref.watch(readyCameraProvider);
    ref.watch(tripDiscoveryFiltersProvider);
    final drawn = ref.watch(searchLayersActiveProvider);
    final shown = ref.watch(tripsShownProvider);
    if (camera == null || !drawn || !shown) {
      return const TripDiscoveryState();
    }

    final sub = camera.events.listen((_) {
      _timer?.cancel();
      _timer = Timer(_debounce, refresh);
    });
    ref.onDispose(() {
      sub.cancel();
      _timer?.cancel();
    });

    ref.listen(reconnectionsProvider, (_, _) {
      if (state.failed) refresh();
    });

    // Vue initiale, ou nouveaux filtres : pas d'attente du prochain geste.
    Future.microtask(refresh);
    return const TripDiscoveryState();
  }

  @override
  DiscoveryRepository get discoveryRepo =>
      ref.read(discoveryRepositoryProvider);

  @override
  DiscoveryView? get view {
    final camera = ref.read(readyCameraProvider);
    if (camera == null) return null;
    final size = camera.size;
    return (
      zoom: camera.pose.zoom,
      viewportMaxPx: math.max(size.width, size.height),
      bounds: camera.visibleBounds,
    );
  }

  @override
  TripDiscoveryFilters get filters => ref.read(tripDiscoveryFiltersProvider);

  @override
  bool get active => ref.mounted;

  @override
  void reportFailure(String what, Failure failure) =>
      debugPrint('$what : $failure');

  /// Les voyages reçus rejoignent les stores (titre, photos, auteur), comme
  /// ceux d'un profil : la feuille d'un voyage s'ouvre sans requête de plus.
  @override
  void received(List<DiscoveryTileResult> tiles) {
    final trips = [for (final tile in tiles) ...tile.trips];
    if (trips.isEmpty) return;
    ingestTripSummaries(ref, [for (final t in trips) t.summary]);
    var profiles = ref.read(profileStoreProvider);
    for (final t in trips) {
      profiles = profiles.insertProfile(t.owner);
    }
    ref.read(profileStoreProvider.notifier).emit(profiles);
  }
}
