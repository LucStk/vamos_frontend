import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/map/objects/plan/plan_node_item.dart';
import 'package:vamos_cartographie/map/objects/plan/plan_tip_item.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_item.dart';
import 'package:vamos_cartographie/map/objects/shared/mobility_runs.dart';

/// Les plans gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout, y compris dans l'outil « Tracer » : seule l'arête qu'on y
/// édite ([except]) en est retirée, puisque l'engine en montre la version
/// vivante. Le reste du plan demeure — une branche se dessine à côté de son
/// hôte, qui doit rester visible — et les autres plans aussi, sinon ils
/// sembleraient disparaître le temps qu'on en dessine un.
///
/// Chaque arête se désigne d'un toucher : `TripEditMode` la sélectionne, et le
/// dock propose d'en faire quelque chose.
List<StoredPlanItem> storedPlanItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera, {
  SketchTarget? except,
}) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];

  // La gomme montre ce qu'elle laisse avant que le disque ne l'ait. Sinon,
  // pas encore lu ou illisible : la carte montre la route seule.
  final rubbed = ref.watch(
    planStoreProvider(tripId).select((s) => s.rub?.shown),
  );
  final plans = rubbed ?? ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return const [];

  // Un calque masqué ne se dessine pas, et ne se touche pas.
  final hidden = ref.watch(hiddenLayersProvider(tripId));
  final order = ref.watch(layerOrderProvider(tripId));
  final items = <StoredPlanItem>[];
  // Du dessous au dessus : le calque du haut de la barre se dessine en
  // dernier.
  for (final plan in orderedLayers(plans, order, (p) => p.id.value).reversed) {
    if (hidden.contains(plan.id)) continue;
    for (final edge in plan.edges) {
      // L'arête en cours d'édition est dessinée par l'outil, depuis l'engine :
      // la version vivante, pas celle du disque.
      if (except != null &&
          plan.id == except.planId &&
          edge.id == except.edgeId) {
        continue;
      }
      final line = plan.lineOf(edge, onRoute: (a) => routePointOf(a, route));
      final world = _projectPoints(line, camera);
      // Une arête peut changer de mobilité ou de provenance en route : une
      // portion par changement, toutes désignant la même arête et la même
      // polyligne.
      for (final (run, mobility, source) in styledRuns(
        line,
        [for (final s in edge.mobilities) (s.startIndex, s.value)],
        [for (final s in edge.sources) (s.startIndex, s.value)],
      )) {
        items.add(
          StoredPlanItem(
            object: MapPlanEdge(
              tripId: tripId,
              planId: plan.id,
              edgeId: edge.id,
            ),
            worldSegments: projectLine(run, camera.latLngToWorldOffset),
            mobility: mobility,
            source: source,
            polyline: RoutePolyline(world),
          ),
        );
      }
    }
  }
  return items;
}

/// Les nœuds des plans gardés, montrés, et leurs bouts libres, d'où le crayon
/// prolonge un tracé.
///
/// Mêmes plans que [storedPlanItems], et même arête retirée ([except]) : son
/// bout est la pointe du crayon.
List<SceneItem> planNodeItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera, {
  SketchTarget? except,
}) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];
  final rubbed = ref.watch(
    planStoreProvider(tripId).select((s) => s.rub?.shown),
  );
  final plans = rubbed ?? ref.watch(storedSketchesProvider(tripId)).value;
  if (plans == null) return const [];

  final hidden = ref.watch(hiddenLayersProvider(tripId));
  final tips = <SceneItem>[];
  final nodes = <SceneItem>[];
  for (final plan in plans) {
    if (hidden.contains(plan.id)) continue;
    // Le bout de l'arête en cours d'édition bouge avec le crayon : ni rond ni
    // poignée à l'endroit où il était.
    final edited = except != null && plan.id == except.planId
        ? plan.edges.where((e) => e.id == except.edgeId).firstOrNull
        : null;
    for (final node in plan.nodes) {
      final point = node.point;
      if (point == null || node.id == edited?.to) continue;
      nodes.add(
        PlanNodeItem(
          object: MapPlanNode(tripId: tripId, planId: plan.id, nodeId: node.id),
          worldPosition: camera.latLngToWorldOffset(point),
        ),
      );
    }
    for (final edge in plan.edges) {
      if (edge == edited || !plan.endsFree(edge)) continue;
      tips.add(
        PlanTipItem(
          object: MapPlanTip(tripId: tripId, planId: plan.id, edgeId: edge.id),
          worldPosition: camera.latLngToWorldOffset(plan.node(edge.to).point!),
        ),
      );
    }
  }
  // Les poignées d'abord : elles passent devant au toucher.
  return [...tips, ...nodes];
}

/// La polyligne complète d'une arête de plan, en coordonnées monde.
///
/// C'est le repère commun du doigt et des pistes : une position dessus se
/// ramène aux sommets qu'indexent les portions. Null si l'arête n'est plus là.
RoutePolyline? planEdgePolyline(
  Ref ref,
  MapPlanEdge edge,
  MapCameraReader camera,
) {
  final route = ref.watch(routeStoreProvider(edge.tripId)).route?.current;
  final plans = ref.watch(storedSketchesProvider(edge.tripId)).value;
  if (route == null || plans == null) return null;

  final plan = plans.where((p) => p.id == edge.planId).firstOrNull;
  final found = plan?.edges.where((e) => e.id == edge.edgeId).firstOrNull;
  if (plan == null || found == null) return null;

  return RoutePolyline(
    _projectPoints(
      plan.lineOf(found, onRoute: (a) => routePointOf(a, route)),
      camera,
    ),
  );
}

List<WorldOffset> _projectPoints(List<LatLng> line, MapCameraReader camera) => [
  for (final p in line) camera.latLngToWorldOffset(p),
];
