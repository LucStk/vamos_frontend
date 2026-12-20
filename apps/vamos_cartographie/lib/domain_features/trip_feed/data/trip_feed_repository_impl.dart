import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:vamos_cartographie/core/erreur_handler.dart';
import 'package:vamos_cartographie/core/graphql/graphql.dart';
import 'package:vamos_cartographie/core/network/network.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';
import 'package:vamos_cartographie/domain_features/trip_feed/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/user_profile/data/user_profile_mappers.dart';
import 'package:discovery_application/discovery_application.dart';

/// Les onglets de la Découverte. Toujours réseau : les tendances bougent.
class TripFeedRepositoryImpl extends TripFeedRepository {
  TripFeedRepositoryImpl(this.ferryClient);

  final Client ferryClient;

  @override
  Future<Either<Failure, TripFeedPage>> tripFeed(
    TripFeedTab tab, {
    int offset = 0,
    int limit = 20,
  }) {
    return guard(() async {
      final data = await ferryClient.execute(
        GTripFeedReq(
          fetchPolicy: FetchPolicy.NetworkOnly,
          vars: GTripFeedVars(tab: tab.toGQL(), offset: offset, limit: limit),
        ),
      );
      final page = data.tripFeed;
      return TripFeedPage(
        trips: [
          for (final t in page.trips)
            DiscoveredTrip(
              summary: t.trip.toTripSummary(),
              owner: t.trip.owner.toUserProfileModel(),
              score: 0,
              daysCount: t.daysCount,
              lengthM: t.lengthM,
              mainMobility: t.mainMobility?.toMobilityDomain(),
              preview: const [],
            ),
        ],
        hasMore: page.hasMore,
      );
    });
  }
}

extension on TripFeedTab {
  GTripFeedTab toGQL() => switch (this) {
    TripFeedTab.forYou => GTripFeedTab.FOR_YOU,
    TripFeedTab.trending => GTripFeedTab.TRENDING,
    TripFeedTab.following => GTripFeedTab.FOLLOWING,
    TripFeedTab.latest => GTripFeedTab.NEW,
  };
}
