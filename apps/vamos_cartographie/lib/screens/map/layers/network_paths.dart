import 'dart:ui';

import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/geosearch_repository.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';

part 'network_paths.g.dart';

/// Les couches des styles (`assets/map/styles/`) qui dessinent les itinéraires
/// et les lignes des réseaux. Seules celles du réseau mis en avant, et de la
/// famille choisie, répondent.
const itineraryLayerIds = [
  'walk-local-network',
  'walk-network',
  'walk-hiking-route',
  'bike-network',
  'bike-cycle-route',
  'train-rail',
  'train-network',
  'ferry-network',
  'bus-network',
  'coach-network',
];

/// Celles des pistes cyclables et des chemins, qu'aucun itinéraire ne nomme.
const plainPathLayerIds = ['walk-trail', 'bike-way'];

/// Ce que dessinent les tuiles de la carte.
@Riverpod(keepAlive: true)
vt.VectorTileLayerController mapTilesController(Ref ref) =>
    vt.VectorTileLayerController();

/// Jusqu'où un doigt peut tomber à côté d'un chemin, en pixels.
const _reach = 12.0;

/// Le point d'un des chemins [layerIds] dessinés près de [touched], ou null.
///
/// Les tuiles disent ce qu'une zone contient, pas où : on part du plus petit
/// carré touché, puis on le coupe en quatre jusqu'à quelques pixels.
Offset? drawnPathNear(
  vt.VectorTileLayerController tiles,
  Offset touched,
  List<String> layerIds,
) {
  bool drawnIn(Rect area) =>
      tiles.queryRenderedFeaturesInRect(area, layerIds: layerIds).isNotEmpty;

  for (final radius in const [_reach / 8, _reach / 4, _reach / 2, _reach]) {
    var area = Rect.fromCircle(center: touched, radius: radius);
    if (!drawnIn(area)) continue;
    while (area.width > _reach / 4) {
      final half = area.size / 2;
      final quarters = [
        for (final corner in [
          area.topLeft,
          area.topCenter,
          area.centerLeft,
          area.center,
        ])
          corner & half,
      ];
      area = quarters.firstWhere(
        drawnIn,
        orElse: () => area.deflate(half.width / 2),
      );
    }
    return area.center;
  }
  return null;
}

/// Les itinéraires ou lignes du réseau [kind] qui passent par [position].
@riverpod
Future<List<PlaceResult>> routesAt(
  Ref ref,
  LatLng position,
  RouteKind kind,
  double radiusM,
) => ref
    .watch(geosearchRepositoryProvider)
    .routesAt(position, kind, radiusM: radiusM);
