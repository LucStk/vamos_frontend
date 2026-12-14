import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/route_cursor.dart';

/// Le curseur de la route : sa fin, à saisir. Tenu, il colle au calque
/// visible le plus proche du doigt, et la route le suit tout de suite : elle
/// recule sur ce qu'elle a parcouru, ou avance de calque en calque. Lâché, le
/// serveur confirme. Sans route, il est au départ du voyage.
///
/// À placer dans un `Stack` qui couvre la carte : il s'y positionne.
class RouteEndHandle extends ConsumerStatefulWidget {
  const RouteEndHandle({super.key, required this.tripId});

  final TripId tripId;

  @override
  ConsumerState<RouteEndHandle> createState() => _RouteEndHandleState();
}

class _RouteEndHandleState extends ConsumerState<RouteEndHandle> {
  /// Où est le doigt tant qu'on tient le curseur, à l'écran.
  Offset? _finger;

  /// Où le curseur colle, sur le calque le plus proche du doigt.
  LatLng? _snap;

  /// La route telle qu'elle était quand on l'a saisie, et sa fin d'alors.
  /// Pendant le geste, la route suit le curseur : sa fin du moment est donc
  /// le curseur lui-même, et ne dit pas d'où l'on est parti.
  List<LatLng> _before = const [];
  WorldOffset? _grabbed;

  static const _size = 30.0;

  /// À moins de tant de pixels de la route, le lâcher est sur elle.
  static const _onRoutePx = 24.0;

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(
      routeStoreProvider(widget.tripId).select((s) => s.route?.current),
    );
    if (route == null) return const SizedBox.shrink();
    final geometry = route.geometry;
    final camera = ref.watch(mapCameraProvider);
    final end = camera.latLngToWorldOffset(
      geometry.isEmpty ? route.startPoint : geometry.last,
    );

    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, _) {
        final snap = _snap;
        final at = snap != null
            ? camera.worldToScreen(camera.latLngToWorldOffset(snap)).value
            : _finger ?? camera.worldToScreen(end).value;
        return Positioned(
          left: at.dx - _size / 2,
          top: at.dy - _size / 2,
          child: GestureDetector(
            onPanStart: (_) => setState(() {
              _finger = camera.worldToScreen(end).value;
              _before = geometry;
              _grabbed = end;
            }),
            onPanUpdate: (d) => _drag(_finger! + d.delta),
            onPanEnd: (_) => _drop(),
            onPanCancel: _cancel,
            child: Tooltip(
              message:
                  'Curseur de la route : glissez-le sur un calque, la '
                  'route le suit',
              child: _Knob(held: _finger != null),
            ),
          ),
        );
      },
    );
  }

  List<StoredSketch> get _plans =>
      ref.read(storedSketchesProvider(widget.tripId)).value ?? const [];

  /// Le doigt bouge : le curseur colle au calque visible le plus proche, et
  /// la route le suit.
  void _drag(Offset finger) {
    final hidden = ref.read(hiddenLayersProvider(widget.tripId));
    final plans = _plans;
    final snap = nearestOnLayers(ref.read(mapCameraProvider), finger, [
      for (final p in plans)
        if (!hidden.contains(p.id) && p.edges.length == 1) p.line,
    ]);
    setState(() {
      _finger = finger;
      _snap = snap;
    });
    final editor = ref.read(routeStoreProvider(widget.tripId).notifier);
    if (snap == null) {
      editor.releaseCursor();
    } else {
      editor.showCursorAt(snap, plans);
    }
  }

  void _cancel() {
    setState(() {
      _finger = null;
      _snap = null;
    });
    ref.read(routeStoreProvider(widget.tripId).notifier).releaseCursor();
  }

  void _drop() {
    final snap = _snap;
    final geometry = _before;
    final end = _grabbed;
    setState(() {
      _finger = null;
      _snap = null;
    });
    final editor = ref.read(routeStoreProvider(widget.tripId).notifier);
    final camera = ref.read(mapCameraProvider);
    Offset screenOf(LatLng p) =>
        camera.worldToScreen(camera.latLngToWorldOffset(p)).value;

    // Lâché sur place, ou loin de tout calque : rien.
    if (snap == null ||
        end == null ||
        (camera.worldToScreen(end).value - screenOf(snap)).distance <
            _size / 2) {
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
      _plans,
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
  Offset? best;
  var bestDistance = double.infinity;
  for (final line in lines) {
    final points = [
      for (final p in line)
        camera.worldToScreen(camera.latLngToWorldOffset(p)).value,
    ];
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i];
      final b = points[i + 1];
      final ab = b - a;
      final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
      final t = len2 == 0
          ? 0.0
          : (((screen - a).dx * ab.dx + (screen - a).dy * ab.dy) / len2).clamp(
              0.0,
              1.0,
            );
      final p = a + ab * t;
      final d = (p - screen).distance;
      if (d < bestDistance) {
        bestDistance = d;
        best = p;
      }
    }
  }
  if (best == null) return null;
  return camera.worldOffsetToLatLng(camera.screenToWorld(ScreenOffset(best)));
}

class _Knob extends StatelessWidget {
  const _Knob({required this.held});

  final bool held;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedScale(
      scale: held ? 1.2 : 1,
      duration: const Duration(milliseconds: 120),
      child: Container(
        width: _RouteEndHandleState._size,
        height: _RouteEndHandleState._size,
        decoration: BoxDecoration(
          color: scheme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.onPrimary, width: 2),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
        child: Icon(Icons.sports_score, size: 18, color: scheme.onPrimary),
      ),
    );
  }
}
