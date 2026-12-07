import 'package:domain_core/domain_core.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/graphql/__generated__/schema.schema.gql.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/bounds_mapper.dart';
import 'package:vamos_cartographie/core/mappers/geometry_mappers/position_mapper.dart';
import 'package:vamos_cartographie/domain_features/atlas/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/mobility_type_mapper.dart';
import 'package:vamos_cartographie/domain_features/trip/data/trip_mappers.dart';
import 'package:vamos_cartographie/domain_features/user_profile/data/user_profile_mappers.dart';

/// ---------------------------------------------------------------------------
/// GraphQL -> Domain
/// ---------------------------------------------------------------------------

extension GTerritoryMapper on GTerritoryData {
  Territory toDomain() => Territory(
    id: TerritoryId(id),
    name: name,
    level: level.toTerritoryLevelDomain(),
    parentId: parentId == null ? null : TerritoryId(parentId!),
    bounds: bounds.toMapBounds(),
    outline: outline == null
        ? null
        : [
            for (final ring in outline!) [for (final p in ring) p.toLatLng()],
          ],
    colorIndex: colorIndex,
  );
}

extension GAtlasPlateMapper on GAtlasPlateData_atlasPlate {
  AtlasPlate toDomain() => AtlasPlate(
    frame: frame.toDomain(),
    ancestors: [for (final t in ancestors) t.toDomain()],
    children: [for (final t in children) t.toDomain()],
    surroundings: [for (final t in surroundings) t.toDomain()],
  );
}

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

extension GTerritoryHitMapper on GSearchTerritoriesData_searchTerritories {
  TerritoryHit toDomain() => TerritoryHit(
    id: TerritoryId(id),
    name: name,
    level: level.toTerritoryLevelDomain(),
    parentName: parentName,
  );
}

extension GTerritoryLevelMapper on GTerritoryLevel {
  TerritoryLevel toTerritoryLevelDomain() => switch (this) {
    GTerritoryLevel.WORLD => TerritoryLevel.world,
    GTerritoryLevel.CONTINENT => TerritoryLevel.continent,
    GTerritoryLevel.COUNTRY => TerritoryLevel.country,
    GTerritoryLevel.REGION => TerritoryLevel.region,
    GTerritoryLevel.SUBREGION => TerritoryLevel.subregion,
    GTerritoryLevel.LOCALITY => TerritoryLevel.locality,
    // Un niveau que ce client ne connaît pas encore : il se dessine et se
    // touche comme les autres, seul son libellé est générique.
    _ => TerritoryLevel.region,
  };
}
