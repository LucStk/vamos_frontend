import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';
import 'package:vamos_cartographie/domain_features/user_profile/data/user_profile_mappers.dart';
import 'package:discovery_application/discovery_application.dart';

/// ---------------------------------------------------------------------------
/// GraphQL -> Domain
/// ---------------------------------------------------------------------------

extension GAtlasPageMapper on GTripsInTerritoriesData_tripsInTerritories {
  AtlasTripPage toDomain() => AtlasTripPage(
    trips: [
      for (final t in trips)
        DiscoveredTrip(
          summary: t.trip.toTripSummary(),
          owner: t.trip.owner.toUserProfileModel(),
          score: t.score,
          daysCount: t.daysCount,
          lengthM: t.lengthM,
          mainMobility: t.mainMobility?.toMobilityDomain(),
          preview: [
            for (final part in t.preview) [for (final p in part) p.toLatLng()],
          ],
        ),
    ],
    totalCount: totalCount,
    hasMore: hasMore,
  );
}
