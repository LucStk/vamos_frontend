import 'dart:math' as math;

import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_paths.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/bikes_on_board_icon.dart';
import 'package:vamos_cartographie/screens/shared/geosearch/route_display.dart';

/// Les noms du chemin touché sur la carte : tous les itinéraires, ou toutes les
/// lignes, qui passent par ce point. Posé au-dessus de la goutte qui le marque,
/// ou dessous s'il n'y a pas la place.
///
/// À placer dans un `Stack` qui couvre la carte.
class NetworkPathPopup extends ConsumerStatefulWidget {
  const NetworkPathPopup({super.key, required this.path, required this.at});

  final MapNetworkPath path;
  final WorldOffset at;

  @override
  ConsumerState<NetworkPathPopup> createState() => _NetworkPathPopupState();
}

class _NetworkPathPopupState extends ConsumerState<NetworkPathPopup> {
  /// Le réseau et la vue du moment où l'on a touché : la molette peut zoomer
  /// pendant que le popup est ouvert.
  late final NetworkHighlight? _network = ref.read(highlightedNetworkProvider);
  late final LatLng _position = ref
      .read(mapCameraProvider)
      .worldOffsetToLatLng(widget.at);
  late final double _radiusM = _searchRadius(
    _position.latitude,
    ref.read(mapCameraProvider).pose.zoom,
  );

  @override
  Widget build(BuildContext context) {
    final network = _network;
    if (network == null) return const SizedBox.shrink();
    final l10n = context.l10n;

    final Widget content;
    if (!widget.path.isItinerary) {
      content = _Message(
        network == NetworkHighlight.bike ? l10n.pathCycleway : l10n.pathTrail,
      );
    } else {
      final routes = ref.watch(
        routesAtProvider(_position, network.routes, _radiusM),
      );
      content = switch (routes) {
        AsyncValue(value: final routes?) when routes.isEmpty => _Message(
          l10n.pathUnnamed,
        ),
        AsyncValue(value: final routes?) => _Routes(routes),
        AsyncValue(hasError: true) => _Message(l10n.pathUnavailable),
        _ => const Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      };
    }

    final camera = ref.watch(mapCameraProvider);
    final safeArea = MediaQuery.paddingOf(context);
    return ListenableBuilder(
      listenable: camera.changes,
      builder: (context, child) => CustomSingleChildLayout(
        delegate: _AbovePoint(camera.worldToScreen(widget.at).value, safeArea),
        child: child,
      ),
      child: Material(
        elevation: 6,
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}

/// Où chercher autour du point, en mètres : quelques pixels, et de près au
/// moins l'écart entre les tuiles, simplifiées, et le tracé du serveur, qui
/// refuse au-delà de 50 km.
double _searchRadius(double latitude, double zoom) {
  final metersPerPixel =
      156543 * math.cos(latitude * math.pi / 180) / math.pow(2, zoom);
  return (6 * metersPerPixel).clamp(60, 50000).toDouble();
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.all(16), child: Text(text));
}

class _Routes extends StatelessWidget {
  const _Routes(this.routes);

  final List<PlaceResult> routes;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final route in routes) _RouteRow(route)],
    ),
  );
}

class _RouteRow extends StatelessWidget {
  const _RouteRow(this.route);

  final PlaceResult route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = route.routeDisplay;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Icon(display.icon, size: 20, color: display.color),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route.name, style: theme.textTheme.titleSmall),
                if (route.subtitle.isNotEmpty)
                  Text(route.subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (route.isTransitLine) BikesOnBoardIcon(route.bikes),
        ],
      ),
    );
  }
}

/// Au-dessus du point, ou dessous faute de place ; toujours dans l'écran.
class _AbovePoint extends SingleChildLayoutDelegate {
  const _AbovePoint(this.point, this.safeArea);

  final Offset point;
  final EdgeInsets safeArea;

  static const _margin = 8.0;

  /// La hauteur de la goutte, plus un peu d'air.
  static const _pinClearance = 36.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(300, constraints.maxWidth - 2 * _margin),
        maxHeight: math.min(240, constraints.maxHeight / 2),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final above = point.dy - _pinClearance - childSize.height;
    return Offset(
      (point.dx - childSize.width / 2).clamp(
        _margin,
        size.width - childSize.width - _margin,
      ),
      above >= safeArea.top + _margin ? above : point.dy + _margin,
    );
  }

  @override
  bool shouldRelayout(_AbovePoint old) =>
      old.point != point || old.safeArea != safeArea;
}
