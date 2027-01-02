import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/route_cursor.dart';
import 'package:path_editor/path_editor.dart';

/// Le curseur de la route : sa fin, à saisir. Tenu, il colle au calque
/// visible le plus proche du doigt, et la route le suit tout de suite : elle
/// recule sur ce qu'elle a parcouru, ou avance de calque en calque. Lâché, le
/// serveur confirme. Sans route, il est au départ du voyage.
///
/// Rien de dessiné ici : la fin de la route est un objet de la scène
/// ([MapTripEnd], ou [MapTripStart] sans route), que `TripEditMode` laisse
/// glisser en tenant [routeEndDragSlot]. Ce widget suit ce geste, et fait
/// bouger la route.
@Dependencies([ModeMachine])
class RouteEndHandle extends ConsumerStatefulWidget {
  const RouteEndHandle({super.key, required this.tripId});

  final TripId tripId;

  @override
  ConsumerState<RouteEndHandle> createState() => _RouteEndHandleState();
}

class _RouteEndHandleState extends ConsumerState<RouteEndHandle> {
  /// Où le curseur colle, sur le calque le plus proche du doigt.
  LatLng? _snap;

  /// La route telle qu'elle était quand on l'a saisie, et sa fin d'alors.
  /// Pendant le geste, la route suit le curseur : sa fin du moment est donc
  /// le curseur lui-même, et ne dit pas d'où l'on est parti. Null : rien de
  /// tenu.
  List<LatLng> _before = const [];
  WorldOffset? _grabbed;

  /// Lâché à moins de tant de pixels de là où on l'a pris : sur place.
  static const _inPlacePx = 15.0;

  /// À moins de tant de pixels de la route, le lâcher est sur elle.
  static const _onRoutePx = 24.0;

  @override
  Widget build(BuildContext context) {
    ref.listen(modeSlotProvider(routeEndDragSlot), (previous, next) {
      if (next == null) {
        if (previous != null && !previous.dropped) _cancel();
        return;
      }
      // Un geste neuf : le précédent, s'il y en a un, a été lâché.
      if (previous == null || previous.dropped) _grab(next);
      if (_grabbed == null) return;
      final camera = ref.read(mapCameraProvider);
      _drag(camera.worldToScreen(next.at).value);
      if (next.dropped) _drop();
    });
    return const SizedBox.shrink();
  }

  /// Saisit la fin de la route ; au départ du voyage, seulement s'il n'y a
  /// pas encore de route.
  void _grab(RouteEndDrag drag) {
    _grabbed = null;
    final route = ref.read(routeStoreProvider(widget.tripId)).route?.current;
    if (route == null) return;
    final geometry = route.geometry;
    if (drag.fromStart && geometry.isNotEmpty) return;
    _before = geometry;
    _grabbed = ref
        .read(mapCameraProvider)
        .latLngToWorldOffset(
          geometry.isEmpty ? route.startPoint : geometry.last,
        );
  }

  List<StoredSketch> get _sketches =>
      ref.read(storedSketchesProvider(widget.tripId)).value ?? const [];

  /// Le doigt bouge : le curseur colle au calque visible le plus proche, et
  /// la route le suit.
  void _drag(Offset finger) {
    final hidden = ref.read(hiddenLayersProvider(widget.tripId));
    final sketches = _sketches;
    final snap = nearestOnLayers(ref.read(mapCameraProvider), finger, [
      for (final p in sketches)
        if (!hidden.contains(p.id) && p.edges.length == 1) p.line,
    ]);
    _snap = snap;
    final editor = ref.read(routeStoreProvider(widget.tripId).notifier);
    if (snap == null) {
      editor.releaseCursor();
    } else {
      editor.showCursorAt(snap, sketches);
    }
  }

  void _cancel() {
    _snap = null;
    _grabbed = null;
    ref.read(routeStoreProvider(widget.tripId).notifier).releaseCursor();
  }

  void _drop() {
    final snap = _snap;
    final geometry = _before;
    final end = _grabbed;
    _snap = null;
    _grabbed = null;
    final editor = ref.read(routeStoreProvider(widget.tripId).notifier);
    final camera = ref.read(mapCameraProvider);
    Offset screenOf(LatLng p) =>
        camera.worldToScreen(camera.latLngToWorldOffset(p)).value;

    // Lâché sur place, ou loin de tout calque : rien.
    if (snap == null ||
        end == null ||
        (camera.worldToScreen(end).value - screenOf(snap)).distance <
            _inPlacePx) {
      editor.releaseCursor();
      return;
    }
    // Pour une ancienne route, que seul le serveur sait déplacer : sur elle,
    // elle recule ; ailleurs, elle avance.
    final back =
        geometry.length >= 2 &&
        (screenOf(closestPointOnPolyline(snap, geometry).point) -
                    screenOf(snap))
                .distance <
            _onRoutePx;
    placeRouteCursor(
      ref,
      context,
      widget.tripId,
      snap,
      _sketches,
      forwardIfUnknown: !back,
    );
  }
}

/// Le point des [lines] le plus proche de [screen], à l'écran : sur une de
/// leurs arêtes, pas seulement un sommet. Null s'il n'y a aucune ligne.
LatLng? nearestOnLayers(
  MapCameraController camera,
  Offset screen,
  List<List<LatLng>> lines,
) {
  // Dans le monde : du monde à l'écran, tout s'agrandit d'autant, le plus
  // proche y est le même. Et ces points-là ne changent pas avec la vue.
  final finger = camera.screenToWorld(ScreenOffset(screen)).value;
  Offset? best;
  var bestDistance = double.infinity;
  for (final line in lines) {
    final points = _worldLines[line] ??= [
      for (final p in line) camera.latLngToWorldOffset(p).value,
    ];
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i];
      final ab = points[i + 1] - a;
      final len2 = ab.distanceSquared;
      final t = len2 == 0
          ? 0.0
          : (((finger - a).dx * ab.dx + (finger - a).dy * ab.dy) / len2).clamp(
              0.0,
              1.0,
            );
      final p = a + ab * t;
      final d = (p - finger).distanceSquared;
      if (d < bestDistance) {
        bestDistance = d;
        best = p;
      }
    }
  }
  return best == null ? null : camera.worldOffsetToLatLng(WorldOffset(best));
}

/// Les lignes des calques en coordonnées monde, gardées avec elles : le doigt
/// les cherche à chaque image.
final _worldLines = Expando<List<Offset>>();
