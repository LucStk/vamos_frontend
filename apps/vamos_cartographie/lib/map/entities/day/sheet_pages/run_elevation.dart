import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terrain_elevation/terrain_elevation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/app_services/elevation/elevation_tile_loader.dart';
import 'package:vamos_cartographie/core/network/elevation_tiles_config.dart';
import 'package:vamos_cartographie/domain_features/day/injection/run_note_providers.dart';
import 'package:vamos_cartographie/domain_features/day/providers/day_providers.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/span_queries.dart';
import 'package:vamos_cartographie/map/modes/shared/helpers/section_slice.dart';

/// Le profil d'altitude du morceau [RunKey], calculé côté client depuis les
/// tuiles d'élévation ([ElevationTilesConfig]) : rien n'est demandé au
/// serveur. Null : pas de géométrie, mobilité sans dénivelé utile
/// ([insightsMobilities]), ou aucune tuile obtenue.
///
/// Le décodage des tuiles tourne dans un isolate (`compute`) ; sur le web,
/// `compute` s'exécute sur le fil principal.
final runElevationProvider = FutureProvider.autoDispose
    .family<ElevationProfile?, RunKey>((ref, key) async {
      final run = ref
          .watch(dayRunsProvider(key.tripId, key.endsAt))
          ?.runs
          .where((r) => r.mobilityId == key.spanId)
          .firstOrNull;
      final geometry = ref.watch(
        routeStoreProvider(key.tripId).select((s) => s.route?.current.geometry),
      );
      final mobility = ref.watch(
        mobilitySpanProvider(
          key.tripId,
          MobilitySpanId(key.spanId.value),
        ).select((m) => m.mobilityType),
      );
      if (run == null || geometry == null) return null;
      if (!insightsMobilities.contains(mobility)) return null;
      final line = sliceBetweenPositions(
        geometry,
        run.range.from,
        run.range.to,
      );
      if (line == null || line.length < 2) return null;

      // La route a changé pendant le chargement : ce calcul est abandonné.
      var cancelled = false;
      ref.onDispose(() => cancelled = true);

      final zoom = elevationZoomFor(
        line,
        maxZoom: ElevationTilesConfig.maxZoom,
      );
      final tiles = await ref
          .read(elevationTileLoaderProvider)
          .load(elevationTilesFor(line, zoom));
      if (cancelled || tiles.isEmpty) return null;

      final result = await compute(
        runElevationJob,
        ElevationJob(
          points: line,
          zoom: zoom,
          tiles: tiles,
          encoding: ElevationTilesConfig.encoding,
        ),
      );
      if (result == null) return null;
      return ElevationProfile(
        points: [
          for (var i = 0; i < result.distancesM.length; i++)
            ElevationPoint(
              distanceM: result.distancesM[i],
              elevationM: result.elevationsM[i],
            ),
        ],
        ascentM: result.ascentM,
        descentM: result.descentM,
        minElevationM: result.minElevationM,
        maxElevationM: result.maxElevationM,
        lengthM: result.lengthM,
      );
    });
