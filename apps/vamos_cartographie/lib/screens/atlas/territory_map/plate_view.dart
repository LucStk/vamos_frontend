import 'package:domain_core/domain_core.dart'
    show MapEdgeInsets, ScreenOffset;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/routing/trip_navigation.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_camera_provider.dart';
import 'package:vamos_cartographie/screens/atlas/providers/atlas_providers.dart';
import 'package:vamos_cartographie/screens/atlas/territory_map/plate_painter.dart';
import 'package:vamos_cartographie/screens/atlas/territory_map/shape_thumbnail.dart';
import 'package:vamos_cartographie/screens/map/camera/flutter_map_camera.dart';
import 'package:vamos_cartographie/screens/map/layers/map_style_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:discovery_application/discovery_application.dart';

/// Marge laissée autour du cadre quand la caméra se recale sur lui.
const _fitPadding = MapEdgeInsets.all(24);

/// La planche de l'Atlas : le tiers supérieur de l'écran.
///
/// Un fond de carte, voilé pour qu'il situe sans se lire, et les territoires
/// du cadre par-dessus. La caméra est **libre** — on peut se promener et
/// pincer comme sur l'Explorer — mais chaque changement de cadre la recale sur
/// le territoire visé, d'un mouvement animé.
///
/// Un **appui** sur le tracé ou le numéro d'un voyage l'ouvre. Ailleurs, deux
/// gestes sur les territoires, qui cohabitent avec ceux de la carte :
///
/// - **appui** sur un territoire : il devient le cadre, et la planche descend
///   d'une échelle. Appui à côté : la sélection est abandonnée. Il passe par
///   `MapOptions.onTap`, donc il ne dispute rien à la carte et arrive déjà en
///   degrés ;
/// - **appui maintenu puis glissement** sur plusieurs territoires : ils sont
///   surlignés au passage du doigt, et le **levé du doigt** valide la
///   sélection. La continuité vient du geste lui-même : un doigt qui balaie ne
///   saute pas de territoire, il n'y a donc pas de voisinage à vérifier.
///
/// L'arbitrage du lasso contre le panoramique tient à la nature des deux
/// gestes et non à un réglage : un appui maintenu n'est reconnu qu'après un
/// temps sans mouvement, un panoramique l'est dès le premier déplacement. Qui
/// glisse tout de suite promène la carte, qui s'arrête d'abord trace un lasso.
/// Le détecteur est donc `translucent` : il entre dans l'arène sans voler le
/// test au doigt à la carte en dessous.
class PlateView extends ConsumerStatefulWidget {
  const PlateView({super.key});

  @override
  ConsumerState<PlateView> createState() => _PlateViewState();
}

class _PlateViewState extends ConsumerState<PlateView>
    with TickerProviderStateMixin {
  late final FlutterMapCamera _camera;
  late final AtlasLastPose _lastPose;
  final _tiles = vt.VectorTileLayerController();

  MapOptions? _options;

  /// La planche projetée, gardée tant que le cadre ne change pas : les
  /// contours sont dans le repère monde, donc ni le déplacement ni le zoom ne
  /// les périment.
  PlateGeometry? _geometry;
  AtlasPlate? _of;

  /// Les territoires traversés par le doigt, tant qu'il n'est pas levé.
  Set<TerritoryId> _pending = const {};

  @override
  void initState() {
    super.initState();
    // `MapCameraLifecycle` est lié à la caméra de l'Explorer ; la planche a la
    // sienne, d'où ces lignes à la main.
    _camera = ref.read(atlasCameraProvider)..attachAnimatedController(this);
    _lastPose = ref.read(atlasLastPoseProvider);
    _camera.changes.addListener(_remember);
  }

  @override
  void dispose() {
    _camera.changes.removeListener(_remember);
    _camera.markDetached(); // on garde la référence : pas de ref dans dispose
    super.dispose();
  }

  /// Retient le point de vue à chaque mouvement, pour le restituer au retour
  /// de l'Explorer. Le lire dans `dispose` serait trop tard : la carte y est
  /// déjà démontée et la caméra n'est plus lisible.
  void _remember() {
    if (_camera.ready.value) _lastPose.value = _camera.pose;
  }

  MapOptions get _mapOptions => _options ??= _buildOptions();

  MapOptions _buildOptions() {
    // Au retour de l'Explorer on reprend la pose quittée ; à la toute
    // première ouverture, le monde, le temps que la planche arrive et que la
    // caméra se recale sur son cadre.
    final resumed = _lastPose.value;
    return MapOptions(
      onMapReady: _camera.markReady,
      initialCameraFit: resumed == null ? _camera.initialCameraFit : null,
      initialCenter: resumed?.center ?? const LatLng(20, 0),
      initialZoom: resumed?.zoom ?? 2,
      onTap: (_, point) => _onTap(point),
      // Les gestes voulus sont énumérés plutôt que soustraits de `all` : il y
      // a deux zooms au double appui (`doubleTapZoom` et
      // `doubleTapDragZoom`), et partir de `all` c'est en reprendre un à
      // chaque drapeau que flutter_map ajoutera.
      interactionOptions: const InteractionOptions(
        flags:
            InteractiveFlag.drag |
            InteractiveFlag.flingAnimation |
            InteractiveFlag.pinchMove |
            InteractiveFlag.pinchZoom |
            InteractiveFlag.scrollWheelZoom,
      ),
    );
  }

  PlateGeometry? _geometryFor(AtlasPlate plate) {
    // `latLngToWorldOffset` lit `mapController.camera`, qui lève avant le
    // montage de la carte : rien à projeter tant qu'elle n'est pas prête.
    if (!_camera.ready.value) return null;
    final kept = _geometry;
    if (kept != null && _of == plate) return kept;
    final built = PlateGeometry.of(plate, _camera);
    _geometry = built;
    _of = plate;
    return built;
  }

  /// Recale la caméra sur le cadre. Animé si la carte est montée.
  void _frame(Territory frame) =>
      _camera.fitBounds(frame.bounds, padding: _fitPadding);

  void _onTap(LatLng point) {
    final geometry = _geometry;
    if (geometry == null) return;
    // Les voyages avant les territoires : ils sont dessinés par-dessus.
    final trip = geometry.hitTrip(
      geometry.world(point),
      ref.read(atlasVisibleTripsProvider),
      _camera.zoomScaleListenable.value,
    );
    if (trip != null) {
      openTripOnMap(context, ref, trip);
      return;
    }
    // Les enfants d'abord : ils sont dans le cadre, donc par-dessus, et un
    // voisin qui mord sur le cadre ne doit pas leur voler l'appui.
    final touched =
        geometry.hit(geometry.world(point)) ??
        _neighbourAt(point, geometry.level);
    if (touched == null) {
      // À côté des territoires : on abandonne la sélection plutôt que de ne
      // rien faire — c'est le seul geste pour revenir à « tout le cadre ».
      ref.read(atlasSelectionProvider.notifier).clear();
      return;
    }
    ref.read(atlasFrameProvider.notifier).enter(touched);
  }

  /// Le territoire de même échelle sous le doigt, hors du cadre.
  ///
  /// Résolu dans l'arbre en mémoire, sur les contours **avec leurs trous** :
  /// viser une enclave répond l'enclave et non le territoire qui l'entoure.
  /// Exact, instantané, et sans requête — c'est ce que le passage en local a
  /// remplacé, là où le serveur renvoyait soixante contours de voisins pour
  /// que le client puisse tester le doigt dessus.
  TerritoryId? _neighbourAt(LatLng point, TerritoryLevel level) {
    // `value` et non `requireValue` : il est nullable et ne lève pas, donc il
    // rend `null` tant que l'arbre descend, ou s'il a échoué.
    final atlas = ref.read(territoryAtlasProvider).value;
    return atlas?.at(point, level)?.id;
  }

  void _sweep(Offset screen) {
    final geometry = _geometry;
    if (geometry == null) return;
    final world = _camera.screenToWorld(ScreenOffset(screen));
    final touched = geometry.hit(world.value);
    if (touched == null || _pending.contains(touched)) return;
    setState(() => _pending = {..._pending, touched});
  }

  void _commit() {
    if (_pending.isEmpty) return;
    ref.read(atlasSelectionProvider.notifier).set(_pending);
    setState(() => _pending = const {});
  }

  @override
  Widget build(BuildContext context) {
    // Le cadre a changé : on recale la caméra dessus. `fitBounds` se protège
    // elle-même d'un appel en pleine frame.
    ref.listen(atlasPlateProvider, (previous, next) {
      final frame = next.value?.frame;
      if (frame == null) return;
      if (previous?.value?.frame == frame) return;
      _frame(frame);
    });

    final plate = ref.watch(atlasPlateProvider);
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLow,
      child: _content(plate, PlateColors.of(theme.colorScheme)),
    );
  }

  Widget _content(AsyncValue<AtlasPlate?> plate, PlateColors colors) {
    if (plate.hasError) return _Empty(message: context.l10n.atlasUnavailable);
    final found = plate.value;
    if (found == null) {
      return plate.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _Empty(message: context.l10n.atlasEmpty);
    }
    // Pas de panneau « rien à dessiner » ici : depuis que le fond de carte
    // est `flutter_map`, il y a toujours quelque chose à voir et de quoi s'en
    // aller (la recherche, le bouton qui remonte), et un panneau le
    // masquerait. Il mentait de surcroît pendant l'arrivée des contours, où
    // aucun territoire n'en a encore : un cadre sans enfant — un département
    // — s'y annonçait vide. L'atlas réellement vide reste couvert au-dessus.
    return _Plate(
      plate: found,
      colors: colors,
      camera: _camera,
      options: _mapOptions,
      tiles: _tiles,
      pending: _pending,
      geometryFor: _geometryFor,
      onSweep: _sweep,
      onCommit: _commit,
    );
  }
}

class _Plate extends ConsumerWidget {
  const _Plate({
    required this.plate,
    required this.colors,
    required this.camera,
    required this.options,
    required this.tiles,
    required this.pending,
    required this.geometryFor,
    required this.onSweep,
    required this.onCommit,
  });

  final AtlasPlate plate;
  final PlateColors colors;
  final FlutterMapCamera camera;
  final MapOptions options;
  final vt.VectorTileLayerController tiles;
  final Set<TerritoryId> pending;
  final PlateGeometry? Function(AtlasPlate) geometryFor;
  final void Function(Offset) onSweep;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(mapStyleProvider);
    final selected = ref.watch(atlasSelectionProvider);
    final trips = ref.watch(atlasVisibleTripsProvider);

    return Stack(
      children: [
        FlutterMap(
          mapController: camera.mapController,
          options: options,
          children: [
            if (style case AsyncData(:final value))
              vt.VectorTileLayer(
                key: ValueKey(value),
                theme: value.theme,
                tileProviders: value.providers,
                rasterSources: value.rasterSources,
                sprites: value.sprites,
                glyphs: value.glyphs,
                controller: tiles,
                logger: const vt.Logger.console(),
              ),
            // Le voile : le fond de carte situe, il ne se lit pas.
            // `expand` parce qu'un enfant non positionné de la pile de
            // flutter_map reçoit des contraintes lâches : un `ColoredBox`
            // sans enfant y serait de taille nulle.
            IgnorePointer(
              child: SizedBox.expand(child: ColoredBox(color: colors.veil)),
            ),
            _Territories(
              plate: plate,
              colors: colors,
              camera: camera,
              selected: selected,
              pending: pending,
              trips: trips,
              geometryFor: geometryFor,
            ),
          ],
        ),
        // Le lasso, au-dessus de la carte mais `translucent` : il entre dans
        // l'arène des gestes sans lui voler le test au doigt.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onLongPressStart: (d) => onSweep(d.localPosition),
            onLongPressMoveUpdate: (d) => onSweep(d.localPosition),
            onLongPressEnd: (_) => onCommit(),
          ),
        ),
        if (plate.parent case final parent?)
          Positioned(left: 12, bottom: 12, child: _UpButton(parent: parent)),
      ],
    );
  }
}

/// Les territoires, posés dans le repère monde et suivis par le `Transform` de
/// la caméra, puis les numéros de légende par-dessus, en pixels d'écran.
class _Territories extends StatelessWidget {
  const _Territories({
    required this.plate,
    required this.colors,
    required this.camera,
    required this.selected,
    required this.pending,
    required this.trips,
    required this.geometryFor,
  });

  final AtlasPlate plate;
  final PlateColors colors;
  final FlutterMapCamera camera;
  final Set<TerritoryId> selected;
  final Set<TerritoryId> pending;
  final List<AtlasTripRow> trips;
  final PlateGeometry? Function(AtlasPlate) geometryFor;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([camera.ready, camera.changes]),
      builder: (context, _) {
        final geometry = geometryFor(plate);
        if (geometry == null) return const SizedBox.shrink();

        return IgnorePointer(
          child: SizedBox.expand(
            // `expand` sur la pile aussi : sans contrainte serrée, un
            // `CustomPaint` sans enfant se dessine sur une taille nulle.
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform(
                  alignment: Alignment.topLeft,
                  transform: camera.transformMatrix,
                  child: CustomPaint(
                    painter: PlatePainter(
                      geometry: geometry,
                      selected: selected,
                      pending: pending,
                      trips: trips,
                      colors: colors,
                      scale: camera.zoomScaleListenable,
                    ),
                  ),
                ),
                CustomPaint(
                  painter: PlateLabelsPainter(
                    geometry: geometry,
                    camera: camera,
                    trips: trips,
                    colors: colors,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Remonter d'une échelle, en **montrant** où l'on va plutôt qu'en le
/// nommant : la forme du territoire supérieur, dessinée dans la vignette.
///
/// Une forme se reconnaît plus vite qu'un nom se lit, et à l'échelle du monde
/// les homonymes sont la règle. Le nom reste tout de même, en étiquette
/// d'accessibilité et en infobulle.
///
/// Le contour est celui que le serveur donne au parent immédiat, simplifié
/// pour son propre parent — et pour le monde, son planisphère, la réunion des
/// continents posée à l'import. La vignette ne retombe sur une flèche que
/// faute de contour, donc après un import qui n'a pas fabriqué de continents.
class _UpButton extends ConsumerWidget {
  const _UpButton({required this.parent});

  static const _side = 56.0;

  final Territory parent;

  /// Un contour suffit : la vignette sait se cadrer sur les anneaux quand la
  /// boîte du territoire est inutilisable, ce qui est le cas du monde entier.
  bool get _drawable => parent.outline?.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: parent.name,
      child: Semantics(
        button: true,
        label: context.l10n.atlasGoUpTo(parent.name),
        child: Material(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.92),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ref.read(atlasFrameProvider.notifier).up(parent.id),
            child: SizedBox.square(
              dimension: _side,
              child: _drawable
                  ? CustomPaint(
                      painter: ShapeThumbnail(
                        rings: parent.outline!,
                        bounds: parent.bounds,
                        fill: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                        stroke: scheme.onSurfaceVariant,
                      ),
                    )
                  : Icon(Icons.arrow_upward, color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
