import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/core/network/reconnection.dart';
import 'package:vamos_cartographie/data/account/auth/providers/providers.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/data/discovery/feed/providers/trip_feed_repository_provider.dart';
import 'package:vamos_cartographie/data/account/user_profile/user_profile.dart';
import 'package:discovery_application/discovery_application.dart';
import 'package:domain_core/domain_core.dart';

part 'discover_feed_provider.g.dart';

/// Un onglet de la Découverte, page par page : la logique est dans
/// `FeedPaging` (discovery_application).
///
/// Gardé en vie : revenir sur la page, ou d'un onglet à l'autre, retrouve la
/// grille où on l'avait laissée au lieu de tout redemander. Repart de la
/// première page quand l'utilisateur se connecte ou se déconnecte — « Pour
/// moi » et « Abonnements » dépendent de qui regarde — et sur [refresh].
@Riverpod(keepAlive: true)
class DiscoverFeed extends _$DiscoverFeed with FeedPaging {
  @override
  DiscoverFeedState build(TripFeedTab tab) {
    ref.watch(currentUserIdProvider);
    ref.listen(reconnectionsProvider, (_, _) {
      if (state.failed) retry();
    });
    return restart();
  }

  @override
  TripFeedRepository get feedRepo => ref.read(tripFeedRepositoryProvider);

  @override
  bool get active => ref.mounted;

  @override
  void reportFailure(String what, Failure failure) =>
      debugPrint('$what : $failure');

  /// Titres, photos et auteurs rejoignent les stores, comme pour l'Atlas :
  /// les cartes s'affichent sans requête de plus.
  @override
  void received(TripFeedPage page) {
    ingestTripSummaries(ref, [for (final t in page.trips) t.summary]);
    var profiles = ref.read(profileStoreProvider);
    for (final t in page.trips) {
      profiles = profiles.insertProfile(t.owner);
    }
    ref.read(profileStoreProvider.notifier).emit(profiles);
  }
}
