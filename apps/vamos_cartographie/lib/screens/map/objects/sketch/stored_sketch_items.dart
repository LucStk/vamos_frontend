import 'package:domain_core/domain_core.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:map_canvas/map_canvas.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/sketch_node_item.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/sketch_tip_item.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_item.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/shared/mobility_runs.dart';
import 'package:path_editor/path_editor.dart';

/// [storedSketchItems] de l'édition, gardés tant que les calques ne changent
/// pas : glisser la fin de la route refait la scène à chaque image, pas eux.
final keptSketchItemsProvider =
    Provider.family<List<StoredSketchItem>, (TripId, MapCameraReader)>(
      (ref, key) => storedSketchItems(ref, key.$1, key.$2),
    );

/// Les tracés gardés du voyage, dessinés en croquis : ce n'est pas encore de la
/// route, et c'est ce que le style hachuré dit.
///
/// Montrés partout, y compris dans l'outil « Tracer » : seule l'arête qu'on y
/// édite ([except]) en est retirée, puisque l'engine en montre la version
/// vivante. Les autres tracés demeurent, sinon ils sembleraient disparaître le
/// temps qu'on en dessine un.
///
/// Chaque arête se désigne d'un toucher : `TripEditMode` la sélectionne, et le
/// dock propose d'en faire quelque chose. [muted] : en lecture, un fond gris
/// transparent que le doigt ne voit pas. [drawnIn] : le calque où le crayon
/// dessine ; les autres pâlissent.
List<StoredSketchItem> storedSketchItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera, {
  SketchTarget? except,
  bool muted = false,
  Id<StoredSketch>? drawnIn,
}) {
  // La gomme montre ce qu'elle laisse avant que le disque ne l'ait. Sinon,
  // pas encore lu ou illisible : la carte montre la route seule.
  final rubbed = ref.watch(
    sketchEditorProvider(tripId).select((s) => s.rub?.shown),
  );
  final sketches = rubbed ?? ref.watch(storedSketchesProvider(tripId)).value;
  if (sketches == null) return const [];

  // Un calque masqué ne se dessine pas, et ne se touche pas.
  final hidden = ref.watch(hiddenLayersProvider(tripId));
  final order = ref.watch(layerOrderProvider(tripId));
  final focus = ref.watch(layersInFocusProvider(tripId));
  final items = <StoredSketchItem>[];
  // Du dessous au dessus : le calque du haut de la barre se dessine en
  // dernier.
  for (final sketch in orderedLayers(
    sketches,
    order,
    (p) => p.id.value,
  ).reversed) {
    if (hidden.contains(sketch.id)) continue;
    for (final edge in sketch.edges) {
      // L'arête en cours d'édition est dessinée par l'outil, depuis l'engine :
      // la version vivante, pas celle du disque.
      if (except != null &&
          sketch.id == except.sketchId &&
          edge.id == except.edgeId) {
        continue;
      }
      final line = sketch.lineOf(edge);
      final world = _projectPoints(line, camera);
      // Une arête peut changer de mobilité ou de provenance en route : une
      // portion par changement, toutes désignant la même arête et la même
      // polyligne.
      for (final (run, mobility, _) in styledRuns(
        line,
        [for (final s in edge.mobilities) (s.startIndex, s.value)],
        [for (final s in edge.sources) (s.startIndex, s.value)],
      )) {
        items.add(
          StoredSketchItem(
            object: MapSketchEdge(
              tripId: tripId,
              sketchId: sketch.id,
              edgeId: edge.id,
            ),
            worldSegments: projectLine(run, camera.latLngToWorldOffset),
            mobility: mobility,
            polyline: RoutePolyline(world),
            focused: focus.contains(sketch.id),
            muted: muted,
            faded: drawnIn != null && sketch.id != drawnIn,
          ),
        );
      }
    }
  }
  return items;
}

/// Les nœuds des tracés gardés, montrés, et leurs bouts libres, d'où le crayon
/// prolonge un tracé.
///
/// Mêmes tracés que [storedSketchItems], et même arête retirée ([except]) : son
/// bout est la pointe du crayon. [handles] : les bouts libres se voient.
List<SceneItem> sketchNodeItems(
  Ref ref,
  TripId tripId,
  MapCameraReader camera, {
  SketchTarget? except,
  bool handles = false,
}) {
  final route = ref.watch(routeStoreProvider(tripId)).route?.current;
  if (route == null) return const [];
  final rubbed = ref.watch(
    sketchEditorProvider(tripId).select((s) => s.rub?.shown),
  );
  final sketches = rubbed ?? ref.watch(storedSketchesProvider(tripId)).value;
  if (sketches == null) return const [];

  final hidden = ref.watch(hiddenLayersProvider(tripId));
  final tips = <SceneItem>[];
  final nodes = <SceneItem>[];
  for (final sketch in sketches) {
    if (hidden.contains(sketch.id)) continue;
    // Le bout de l'arête en cours d'édition bouge avec le crayon : ni rond ni
    // poignée à l'endroit où il était.
    final edited = except != null && sketch.id == except.sketchId
        ? sketch.edges.where((e) => e.id == except.edgeId).firstOrNull
        : null;
    for (final node in sketch.nodes) {
      final point = node.point;
      if (node.id == edited?.to) continue;
      nodes.add(
        SketchNodeItem(
          object: MapSketchNode(
            tripId: tripId,
            sketchId: sketch.id,
            nodeId: node.id,
          ),
          worldPosition: camera.latLngToWorldOffset(point),
        ),
      );
    }
    for (final edge in sketch.edges) {
      if (edge == edited || !sketch.endsFree(edge)) continue;
      tips.add(
        SketchTipItem(
          object: MapSketchTip(
            tripId: tripId,
            sketchId: sketch.id,
            edgeId: edge.id,
          ),
          worldPosition: camera.latLngToWorldOffset(sketch.node(edge.to).point),
          color: handles
              ? MobilityAppearances.of(edge.mobilities.last.value).color
              : null,
        ),
      );
    }
  }
  // Les poignées d'abord : elles passent devant au toucher.
  return [...tips, ...nodes];
}

/// La polyligne complète d'une arête de tracé, en coordonnées monde.
///
/// C'est le repère commun du doigt et des pistes : une position dessus se
/// ramène aux sommets qu'indexent les portions. Null si l'arête n'est plus là.
RoutePolyline? sketchEdgePolyline(
  Ref ref,
  MapSketchEdge edge,
  MapCameraReader camera,
) {
  final sketches = ref.watch(storedSketchesProvider(edge.tripId)).value;
  if (sketches == null) return null;

  final sketch = sketches.where((p) => p.id == edge.sketchId).firstOrNull;
  final found = sketch?.edges.where((e) => e.id == edge.edgeId).firstOrNull;
  if (sketch == null || found == null) return null;

  return RoutePolyline(_projectPoints(sketch.lineOf(found), camera));
}

List<WorldOffset> _projectPoints(List<LatLng> line, MapCameraReader camera) => [
  for (final p in line) camera.latLngToWorldOffset(p),
];
