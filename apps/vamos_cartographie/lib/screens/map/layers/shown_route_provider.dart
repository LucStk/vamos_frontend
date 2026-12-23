import 'package:latlong2/latlong.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/shared/geosearch/injection/geosearch_providers.dart';

part 'shown_route_provider.g.dart';

/// L'itinéraire (GR, véloroute, ligne de transport) choisi dans la recherche, dont la carte montre
/// le tracé. Un seul à la fois ; il reste d'un mode à l'autre, pour servir de
/// guide quand on trace son voyage, jusqu'à ce qu'on ferme sa pastille.
@Riverpod(keepAlive: true)
class ShownRoute extends _$ShownRoute {
  @override
  PlaceResult? build() => null;

  void show(PlaceResult route) => state = route;

  void clear() => state = null;
}

/// Le tracé de l'itinéraire [id], ligne par ligne.
@riverpod
Future<List<List<LatLng>>> routeTrace(Ref ref, String id) =>
    ref.watch(geosearchRepositoryProvider).routeTrace(id);

/// Les arrêts de la ligne [id] : arrêts de bus, gares ou ports.
@riverpod
Future<List<RouteStop>> routeStops(Ref ref, String id) =>
    ref.watch(geosearchRepositoryProvider).routeStops(id);
