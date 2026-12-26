import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_editor/path_editor.dart' show MobilityType;
import 'package:trip_map_modes/trip_map_modes.dart' show ExploreMode, SketchToolMode;

import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/map_gesture_handler.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/map_style_provider.dart';
import 'package:vamos_cartographie/screens/map/layers/network_highlight.dart';
import 'package:vamos_cartographie/screens/map/layers/network_paths.dart';
import 'package:vamos_cartographie/screens/map/layers/network_tiles_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/screens/map/rendering/map_scene_paint.dart';
import 'package:vamos_cartographie/screens/map/rendering/route_stop_names.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class MapCanvas extends ConsumerStatefulWidget {
  const MapCanvas({super.key});

  @override
  ConsumerState<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends ConsumerState<MapCanvas> {
  MapOptions? _options;
  FlutterMapCamera? _optionsCamera;
  bool? _optionsPanAllowed;

  /// L'archive des réseaux est demandée au premier réseau qu'elle porte, puis
  /// gardée : la retirer ferait recharger toute la carte.
  bool _networksWanted = false;

  MapOptions _optionsFor(FlutterMapCamera camera, bool panAllowed) {
    if (_options == null ||
        !identical(_optionsCamera, camera) ||
        _optionsPanAllowed != panAllowed) {
      _optionsCamera = camera;
      _optionsPanAllowed = panAllowed;

      _options = MapOptions(
        onMapReady: camera.markReady,
        initialCameraFit: camera.initialCameraFit,
        initialCenter: const LatLng(46.8, 2.2),
        initialZoom: 7,
        interactionOptions: InteractionOptions(
          flags: panAllowed
              ? InteractiveFlag.all &
                    ~InteractiveFlag.doubleTapZoom &
                    ~InteractiveFlag.rotate
              : InteractiveFlag.all &
                    ~InteractiveFlag.doubleTapZoom &
                    ~InteractiveFlag.rotate &
                    ~InteractiveFlag.drag,
        ),
      );
    }
    return _options!;
  }

  @override
  Widget build(BuildContext context) {
    final camera = ref.watch(mapCameraProvider);
    final panAllowed = ref.watch(mapGestureHandlerProvider);
    final styleAsync = ref.watch(mapStyleProvider);
    // La carte met en avant le réseau d'une mobilité (`global-state`
    // « mobility » du style) : pendant le tracé, celle du tracé ; en
    // exploration, celle choisie dans le panneau du fond de carte. Ailleurs :
    // rien, faute de bouton pour l'éteindre.
    final mode = ref.watch(
      mapModeProvider.select(
        (m) => switch (m) {
          SketchToolMode() => _Highlighting.sketch,
          ExploreMode() => _Highlighting.explore,
          _ => _Highlighting.none,
        },
      ),
    );
    final mobility = switch (mode) {
      _Highlighting.sketch => ref.watch(sketchMobilityTypeProvider),
      _Highlighting.explore => ref.watch(highlightedNetworkProvider)?.mobility,
      _Highlighting.none => null,
    };

    // Une seule famille d'itinéraires (GR, Vélodyssée...), choisie avec le
    // réseau : pas pendant le tracé.
    final family = mode == _Highlighting.explore
        ? ref.watch(highlightedFamilyProvider)
        : null;

    _networksWanted |= switch (mobility) {
      MobilityType.walk ||
      MobilityType.bike ||
      MobilityType.train ||
      MobilityType.boat ||
      MobilityType.bus => true,
      _ => false,
    };
    final withNetworks = _networksWanted
        ? ref.watch(tileProvidersWithNetworksProvider)
        : null;

    return Stack(
      children: [
        FlutterMap(
          mapController: camera.mapController,
          options: _optionsFor(camera, panAllowed),
          children: [
            if (styleAsync case AsyncData(:final value))
              vt.VectorTileLayer(
                key: ValueKey(value),
                theme: value.theme.withGlobalState({
                  'mobility': mobility?.name,
                  'famille': family?.id ?? '',
                  // Ses GR et ses véloroutes remplacent ceux d'OpenFreeMap.
                  'reseaux': withNetworks != null,
                }),
                tileProviders: withNetworks ?? value.providers,
                rasterSources: value.rasterSources,
                sprites: value.sprites,
                glyphs: value.glyphs,
                controller: ref.watch(mapTilesControllerProvider),
                logger: const vt.Logger.console(),
              ),
            const RouteStopNames(),
            MapScenePaint(),
          ],
        ),
        if (styleAsync.isLoading)
          const Center(child: CupertinoActivityIndicator()),
        if (styleAsync.hasError)
          Center(
            child: Text(context.l10n.loadError('${styleAsync.error}')),
          ),
      ],
    );
  }
}

/// D'où vient le réseau mis en avant sur la carte.
enum _Highlighting { sketch, explore, none }
