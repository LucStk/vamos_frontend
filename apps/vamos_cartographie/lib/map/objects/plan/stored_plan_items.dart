import 'package:domain_core/domain_core.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/data/mappers/stored_sketch_mapper.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_item.dart';
import 'package:vamos_cartographie/map/objects/shared/mobility_runs.dart';

/// Les plans gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout, y compris dans l'outil « Tracer » : seul le plan qu'on y
/// édite ([except]) en est retiré, puisque le slot en montre la version
/// vivante. Les autres restent visibles, sinon ils sembleraient disparaître le
/// temps qu'on en dessine un.
///
/// Chaque arête se désigne d'un toucher : `TripEditMode` la sélectionne, et le
/// dock propose d'en faire quelque chose.
List<StoredPlanItem> storedPlanItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera, {
  Id<StoredSketch>? except,
}) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];

  // Pas encore lu, ou illisible : la carte montre la route seule.
  final plans = ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return const [];

  return [
    for (final plan in plans)
      // Le plan en cours d'édition est dessiné par l'outil, depuis le slot :
      // la version vivante, pas celle du disque.
      if (plan.id != except)
        for (final edge in plan.edges)
        // Une arête peut changer de mobilité en route : une portion par
        // changement, toutes désignant la même arête.
        for (final (line, mobility) in mobilityRuns(
          plan.lineOf(edge, onRoute: (a) => routePointOf(a, route)),
          [for (final s in edge.mobilities) (s.startIndex, s.value)],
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
