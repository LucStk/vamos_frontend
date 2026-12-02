import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_item.dart';

/// Les plans gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout où ils ne sont pas en cours d'édition — en lecture du
/// voyage et en édition sans outil. Dans l'outil « Tracer », c'est le tracé du
/// slot qui est dessiné : la version vivante, pas celle du disque.
///
/// Chaque arête se désigne d'un toucher : `TripEditMode` la sélectionne, et le
/// dock propose d'en faire quelque chose.
List<StoredPlanItem> storedPlanItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera,
) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];

  // Pas encore lu, ou illisible : la carte montre la route seule.
  final plans = ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return const [];

  return [
    for (final plan in plans)
      for (final edge in plan.edges)
        // Une arête peut changer de mobilité en route : une portion par
        // changement, toutes désignant la même arête.
        for (final (line, mobility) in _mobilityRuns(
          plan.lineOf(edge, onRoute: (a) => routePointOf(a, route)),
          edge.mobilities,
        ))
          StoredPlanItem(
            object: MapPlanEdge(
              tripId: tripId,
              planId: plan.id,
              edgeId: edge.id,
            ),
            worldSegments: projectLine(line, camera.latLngToWorldOffset),
            mobility: mobility,
          ),
  ];
}

/// Les portions d'une polyligne, coupées à chaque changement de mobilité.
///
/// Une portion court jusqu'au début de la suivante : chaque borne est une
/// coupure, comme pour l'aperçu d'itinéraire.
Iterable<(List<LatLng>, MobilityType)> _mobilityRuns(
  List<LatLng> line,
  List<StoredSpan<MobilityType>> spans,
) {
  if (line.length < 2 || spans.isEmpty) return [];

  final last = line.length - 1;
  final cuts = {0, last, for (final s in spans) s.startIndex}
      .where((i) => i >= 0 && i <= last)
      .toList()
    ..sort();

  return [
    for (var i = 0; i < cuts.length - 1; i++)
      (line.sublist(cuts[i], cuts[i + 1] + 1), _mobilityAt(spans, cuts[i])),
  ];
}

/// La mobilité qui couvre [index] : la dernière portion commencée avant lui.
MobilityType _mobilityAt(List<StoredSpan<MobilityType>> spans, int index) {
  var value = spans.first.value;
  for (final span in spans) {
    if (span.startIndex > index) break;
    value = span.value;
  }
  return value;
}
