// map/modes/sketch_mode/providers/sketch_endpoint_items_provider.dart
import 'package:map_canvas/map_canvas.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:path_editor/path_editor.dart';

part 'sketch_endpoint_items_provider.g.dart';

/// Vrai tant que le tracé en cours, parti de [spot], n'a aucun point hors du
/// rayon de [item].
///
/// Dérivé des points du tracé, donc sans état à garder : dès qu'un point est
/// sorti du rayon, c'est faux, et le reste même si le crayon revient (boucle).
/// `every` s'arrête au premier point hors rayon ; sans point, c'est vrai :
/// l'icône est cachée dès la saisie, le crayon prend sa place.
bool _pencilStillOn(
  SketchDraft? draft,
  SceneItem item,
  double zoomScale,
  RouteSpot spot,
) {
  // Un tracé parti d'un autre tracé ne cache aucune extrémité de route : il
  // n'en vient pas.
  if (draft?.startAnchor case RouteSketchAnchor(spot: final from)
      when from == spot) {
    return draft!.points.every((p) => item.isHitAt(p, zoomScale));
  }
  return false;
}

/// Icône de départ de la route, absente tant que le crayon parti d'elle ne
/// l'a pas quittée.
@Riverpod(keepAlive: true)
TripStartItem? sketchOriginItem(
  Ref ref,
  TripId tripId,
  MapCameraReader camera,
) {
  final item = ref.watch(tripOriginItemProvider(tripId, camera));
  if (item == null) return null;

  final zoom = camera.zoomScale;
  // On sélectionne un bool : le provider ne se recalcule qu'à la bascule,
  // pas à chaque point dessiné.
  final hidden = ref.watch(
    sketchEditorProvider(tripId).select(
      (e) => _pencilStillOn(e.draft, item, zoom, const RouteStartSpot()),
    ),
  );
  return hidden ? null : item;
}

/// Icône d'arrivée de la route, même règle.
@Riverpod(keepAlive: true)
TripEndItem? sketchEndItem(Ref ref, TripId tripId, MapCameraReader camera) {
  final item = ref.watch(tripEndItemProvider(tripId, camera));
  if (item == null) return null;

  final zoom = camera.zoomScale;
  final hidden = ref.watch(
    sketchEditorProvider(tripId).select(
      (e) => _pencilStillOn(e.draft, item, zoom, const RouteEndSpot()),
    ),
  );
  return hidden ? null : item;
}
