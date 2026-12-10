import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/route_cursor.dart';

/// La fin de la route effectuée, à saisir : la glisser sur la route la fait
/// reculer jusque-là, la glisser ailleurs la fait avancer sur l'itinéraire
/// suivi jusqu'au plus près du lâcher.
///
/// À placer dans un `Stack` qui couvre la carte : il s'y positionne.
class RouteEndHandle extends ConsumerStatefulWidget {
  const RouteEndHandle({super.key, required this.tripId});

  final TripId tripId;

  @override
  ConsumerState<RouteEndHandle> createState() => _RouteEndHandleState();
}

class _RouteEndHandleState extends ConsumerState<RouteEndHandle> {
  /// Où est la poignée tant qu'on la tient, à l'écran.
  Offset? _held;

  static const _size = 30.0;

  /// À moins de tant de pixels de la route, le lâcher est sur elle.
  static const _onRoutePx = 24.0;

  @override
  Widget build(BuildContext context) {
    final geometry = ref.watch(
      routeStoreProvider(
        widget.tripId,
      ).select((s) => s.route?.current.geometry),
    );
    if (geometry == null || geometry.length < 2) return const SizedBox.shrink();
    final camera = ref.watch(mapCameraProvider);
    final end = camera.latLngToWorldOffset(geometry.last);

    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, _) {
        final at = _held ?? camera.worldToScreen(end).value;
        return Positioned(
          left: at.dx - _size / 2,
          top: at.dy - _size / 2,
          child: GestureDetector(
            onPanStart: (_) =>
                setState(() => _held = camera.worldToScreen(end).value),
            onPanUpdate: (d) => setState(() => _held = _held! + d.delta),
            onPanEnd: (_) => _drop(geometry),
            onPanCancel: () => setState(() => _held = null),
            child: Tooltip(
              message:
                  'Fin de la route : glissez-la sur la route pour la '
                  "reculer, ou sur l'itinéraire suivi pour l'avancer",
              child: _Knob(held: _held != null),
            ),
          ),
        );
      },
    );
  }

  void _drop(List<LatLng> geometry) {
    final drop = _held;
    setState(() => _held = null);
    if (drop == null) return;
    final camera = ref.read(mapCameraProvider);
    Offset screenOf(LatLng p) =>
        camera.worldToScreen(camera.latLngToWorldOffset(p)).value;

    // Lâchée sur place : rien.
    if ((screenOf(geometry.last) - drop).distance < _size / 2) return;

    final target = camera.worldOffsetToLatLng(
      camera.screenToWorld(ScreenOffset(drop)),
    );
    final onRoute = closestPointOnPolyline(target, geometry);
    final back = (screenOf(onRoute.point) - drop).distance < _onRoutePx;
    if (!back) {
      final follows =
          (ref.read(storedCompositionsProvider(widget.tripId)).value ??
                  const <StoredComposition>[])
              .any((c) => c.followed);
      if (!follows) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              "Pour avancer la route, suivez d'abord un itinéraire : le "
              'drapeau sur la fiche d’un calque composé.',
            ),
          ),
        );
        return;
      }
    }
    moveRouteEndTo(ref, context, widget.tripId, target, forward: !back);
  }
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
