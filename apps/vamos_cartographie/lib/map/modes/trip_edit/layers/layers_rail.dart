import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/mobility_type_display.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_confrontation_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/local_sketch_match.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';

/// Les calques du voyage, dans une barre fine au milieu à droite de la carte,
/// du dessus en haut au dessous en bas. Tout en bas, la route : le calque 0,
/// verrouillé, auquel les autres s'accrochent.
///
/// Chaque calque est une icône numérotée. La toucher ouvre sa fiche à côté
/// de la barre : son nom, ce à quoi il tient, et de quoi le masquer, le
/// fondre ou le supprimer. La fiche se ferme quand on touche ailleurs ou que
/// la souris la quitte. Une icône glisse dès qu'on la prend, pour
/// ranger les calques. Pendant que la carte bouge, la barre s'efface presque.
class LayersRail extends ConsumerStatefulWidget {
  const LayersRail({super.key, required this.tripId, required this.mode});

  final TripId tripId;

  /// Le mode d'édition : le crayon en main, le recalage de son tracé
  /// s'affiche en calque temporaire.
  final TripMode mode;

  @override
  ConsumerState<LayersRail> createState() => _LayersRailState();
}

class _LayersRailState extends ConsumerState<LayersRail> {
  /// Le calque dont la fiche est ouverte : un id de calque, ou [_route].
  Object? _open;

  /// La route, calque 0, en clé de [_open].
  static const _route = #route;

  /// Le recalage en cours, calque temporaire, en clé de [_open].
  static const _match = #match;

  /// Les calques choisis pour une composition, dans l'ordre ; null hors du
  /// mode composition.
  List<Id<StoredSketch>>? _composing;

  /// La carte bouge sous la main de l'utilisateur.
  bool _moving = false;
  StreamSubscription<MapEvent>? _events;
  Timer? _still;

  TripId get _tripId => widget.tripId;

  @override
  void initState() {
    super.initState();
    _events = ref.read(mapCameraProvider).events.listen(_onMapEvent);
  }

  @override
  void dispose() {
    _events?.cancel();
    _still?.cancel();
    super.dispose();
  }

  void _onMapEvent(MapEvent e) {
    if (!_byUser(e.source)) return;
    if (!_moving) setState(() => _moving = true);
    _still?.cancel();
    _still = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _moving = false);
    });
  }

  static bool _byUser(MapEventSource source) => switch (source) {
    MapEventSource.onDrag ||
    MapEventSource.onMultiFinger ||
    MapEventSource.scrollWheel ||
    MapEventSource.flingAnimationController => true,
    _ => false,
  };

  void _edit(void Function(PlanEditor s) intent) {
    setState(() => _open = null);
    ref.applyTransition(editingPlan(_tripId, intent));
  }

  void _reorder(List<Object> layers, int from, int to) {
    final ids = [for (final l in layers) _idOf(l)];
    final id = ids.removeAt(from);
    ids.insert(to, id);
    ref.read(layerOrderProvider(_tripId).notifier).set(ids);
  }

  /// L'id brut d'un calque de la barre : esquisse ou composition.
  static String _idOf(Object layer) => switch (layer) {
    StoredSketch p => p.id.value,
    StoredComposition c => c.id.value,
    _ => throw ArgumentError(layer),
  };

  /// Touche un calque en mode composition : il entre dans la composition, ou
  /// en sort s'il y était.
  void _pick(Id<StoredSketch> id) => setState(() {
    final picked = _composing!;
    _composing = picked.contains(id)
        ? [
            for (final p in picked)
              if (p != id) p,
          ]
        : [...picked, id];
  });

  /// Met les calques choisis bout à bout, et garde la composition en haut de
  /// la barre. S'ils ne se suivent pas, le dit et reste en mode composition.
  void _compose(List<StoredSketch> plans, List<Object> layers) {
    final picked = _composing!;
    final route = ref.read(routeStoreProvider(_tripId)).route?.current;
    ({LatLng start, LatLng end})? endsOf(Id<StoredSketch> id) {
      final plan = plans.where((p) => p.id == id).firstOrNull;
      if (plan == null || plan.edges.length != 1) return null;
      if (route == null && plan.routeNodes.isNotEmpty) return null;
      final line = plan.lineOf(
        plan.edges.single,
        onRoute: (a) => routePointOf(a, route!),
      );
      return (start: line.first, end: line.last);
    }

    final pieces = chained(picked, endsOf);
    if (pieces == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            picked.length < 2
                ? 'Choisissez au moins deux calques.'
                : 'Ces calques ne se suivent pas bout à bout, dans cet ordre.',
          ),
        ),
      );
      return;
    }
    final now = DateTime.now();
    final composition = StoredComposition(
      id: Id<StoredComposition>(
        'compo-${_tripId.value}-${now.microsecondsSinceEpoch}',
      ),
      pieces: pieces,
      updatedAt: now,
    );
    final repo = ref.read(routeSketchesRepositoryProvider);
    repo
        .saveComposition(_tripId, composition)
        .catchError((Object e) => debugPrint('Composition : échec ($e)'));
    ref.invalidate(storedCompositionsProvider(_tripId));
    ref.read(layerOrderProvider(_tripId).notifier).set([
      composition.id.value,
      for (final l in layers) _idOf(l),
    ]);
    setState(() => _composing = null);
  }

  /// Fait de [composition] l'itinéraire suivi, ou ne suit plus rien s'il
  /// l'était déjà.
  void _follow(StoredComposition composition) {
    ref
        .read(routeSketchesRepositoryProvider)
        .follow(_tripId, composition.followed ? null : composition.id)
        .catchError((Object e) => debugPrint('Itinéraire : échec ($e)'));
    ref.invalidate(storedCompositionsProvider(_tripId));
  }

  void _dropComposition(StoredComposition composition) {
    setState(() => _open = null);
    ref
        .read(routeSketchesRepositoryProvider)
        .removeComposition(_tripId, composition.id)
        .catchError((Object e) => debugPrint('Composition : échec ($e)'));
    ref.invalidate(storedCompositionsProvider(_tripId));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final plans = ref.watch(storedSketchesProvider(_tripId)).value ?? const [];
    final compositions =
        ref.watch(storedCompositionsProvider(_tripId)).value ?? const [];
    final layers = orderedLayers<Object>(
      [...plans, ...compositions],
      ref.watch(layerOrderProvider(_tripId)),
      _idOf,
    );
    final composedBorn = [...compositions]
      ..sort((a, b) => a.id.value.compareTo(b.id.value));
    final composing = _composing;
    // Le numéro d'un calque suit sa naissance, pas sa place : il ne change
    // pas quand on le range.
    final born = [...plans]..sort((a, b) => a.id.value.compareTo(b.id.value));
    String nameOf(StoredSketch p) => p.title ?? 'Calque ${born.indexOf(p) + 1}';
    String compositionName(StoredComposition c) =>
        c.title ?? 'Composition ${composedBorn.indexOf(c) + 1}';
    Color colorOf(StoredSketch? p) {
      final mobility = p?.edges.firstOrNull?.mobilities.first.value;
      return mobility == null
          ? scheme.onSurfaceVariant
          : MobilityAppearances.of(mobility).color;
    }

    /// Les morceaux d'une composition, en petites icônes, pour sa fiche.
    Widget piecesOf(StoredComposition c) => Wrap(
      spacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, piece) in c.pieces.indexed) ...[
          if (i > 0) Icon(Icons.arrow_forward, size: 12, color: scheme.outline),
          Builder(
            builder: (_) {
              final plan = plans.where((p) => p.id == piece.layer).firstOrNull;
              return Tooltip(
                message: plan == null
                    ? 'Calque manquant'
                    : '${nameOf(plan)}${piece.reversed ? ', à rebours' : ''}',
                child: _LayerIcon(
                  rank: plan == null ? 0 : born.indexOf(plan) + 1,
                  color: plan == null ? scheme.error : colorOf(plan),
                  selected: false,
                  mobility: plan?.edges.firstOrNull?.mobilities.first.value,
                  source: plan?.edges.firstOrNull?.sources.first.value,
                ),
              );
            },
          ),
        ],
      ],
    );
    final hidden = ref.watch(hiddenLayersProvider(_tripId));
    final hasRoute =
        ref.watch(routeStoreProvider(_tripId)).route?.current != null;

    // Le recalage du tracé en cours, tant que le crayon est en main : un
    // calque temporaire, que la baguette applique.
    final pencil = widget.mode is SketchEdition
        ? widget.mode as SketchEdition
        : null;
    final camera = ref.watch(mapCameraProvider);
    final match = pencil == null
        ? null
        : ref.watch(localSketchMatchProvider(camera)).value;
    final matched = match != null && match.stats.matchedLength > 0;
    final sourceId = ref.watch(
      currentPlanProvider.select((s) => s.target?.planId),
    );
    final source = plans.where((p) => p.id == sourceId).firstOrNull;
    final matchHidden = ref.watch(matchPreviewHiddenProvider);

    String attachment(StoredSketch plan) {
      if (plan.routeNodes.isNotEmpty) return 'Tient à la Route';
      final edge = plan.edges.firstOrNull;
      final on = edge == null ? null : plan.node(edge.from).on;
      final host = plans.where((p) => p.id == on).firstOrNull;
      return host == null ? 'Ne tient à rien' : 'Tient à ${nameOf(host)}';
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: AnimatedOpacity(
          opacity: _moving ? 0.25 : 1,
          duration: const Duration(milliseconds: 200),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.5,
              maxWidth: 40,
            ),
            child: Material(
              elevation: 3,
              color: scheme.surface,
              borderRadius: BorderRadius.circular(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (composing == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Tooltip(
                        message: layers.isEmpty
                            ? 'Aucun calque : tracez au crayon pour en créer un.'
                            : 'Calques',
                        child: Icon(
                          Icons.layers,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...[
                    // Mode composition : on touche les calques dans l'ordre,
                    // puis on valide.
                    IconButton(
                      tooltip: 'Composer ces calques',
                      visualDensity: VisualDensity.compact,
                      color: scheme.primary,
                      icon: const Icon(Icons.check, size: 20),
                      onPressed: () => _compose(plans, layers),
                    ),
                    IconButton(
                      tooltip: 'Renoncer',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => setState(() => _composing = null),
                    ),
                  ],
                  if (layers.isNotEmpty || matched)
                    const Divider(height: 1, indent: 8),
                  if (matched)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _LayerEntry(
                        rank: source == null
                            ? plans.length + 1
                            : born.indexOf(source) + 1,
                        name: source == null
                            ? 'Recalage du nouveau tracé'
                            : 'Recalage de ${nameOf(source)}',
                        attachment: "Temporaire : la baguette l'applique",
                        mobility:
                            source?.edges.firstOrNull?.mobilities.first.value,
                        source: GeometrySource.matched,
                        base: false,
                        temporary: true,
                        open: _open == _match,
                        visible: !matchHidden,
                        onTap: () => setState(
                          () => _open = _open == _match ? null : _match,
                        ),
                        onClose: () {
                          if (_open == _match) setState(() => _open = null);
                        },
                        onToggle: () => ref
                            .read(matchPreviewHiddenProvider.notifier)
                            .toggle(),
                        onApply: () {
                          setState(() => _open = null);
                          ref.applyTransition(
                            pencil!.snap(sketchSectionsOf(match, camera)),
                          );
                        },
                        onMerge: null,
                        onDelete: null,
                      ),
                    ),
                  Flexible(
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: layers.length,
                      onReorderItem: (from, to) => _reorder(layers, from, to),
                      itemBuilder: (context, i) {
                        final layer = layers[i];
                        if (layer is StoredComposition) {
                          return ReorderableDragStartListener(
                            key: ValueKey(layer.id),
                            index: i,
                            child: _LayerEntry(
                              rank: composedBorn.indexOf(layer) + 1,
                              name: compositionName(layer),
                              attachment: layer.followed
                                  ? 'Itinéraire suivi : la route avance sur lui'
                                  : '${layer.pieces.length} calques bout à bout',
                              followed: layer.followed,
                              onFollow: () => _follow(layer),
                              pieces: piecesOf(layer),
                              mobility: null,
                              base: false,
                              composite: true,
                              open: _open == layer.id,
                              visible: true,
                              onTap: () => setState(
                                () =>
                                    _open = _open == layer.id ? null : layer.id,
                              ),
                              onClose: () {
                                if (_open == layer.id) {
                                  setState(() => _open = null);
                                }
                              },
                              onToggle: null,
                              onMerge: null,
                              onDelete: () => _dropComposition(layer),
                            ),
                          );
                        }
                        final plan = layer as StoredSketch;
                        final pickedAt = composing?.indexOf(plan.id);
                        return ReorderableDragStartListener(
                          key: ValueKey(plan.id),
                          index: i,
                          child: _LayerEntry(
                            picked: pickedAt == null || pickedAt < 0
                                ? null
                                : pickedAt + 1,
                            rank: born.indexOf(plan) + 1,
                            name: nameOf(plan),
                            attachment: attachment(plan),
                            mobility:
                                plan.edges.firstOrNull?.mobilities.first.value,
                            source: plan.edges.firstOrNull?.sources.first.value,
                            open: _open == plan.id,
                            base: false,
                            visible: !hidden.contains(plan.id),
                            onTap: composing != null
                                ? () => _pick(plan.id)
                                : () => setState(
                                    () => _open = _open == plan.id
                                        ? null
                                        : plan.id,
                                  ),
                            onCompose: () => setState(() {
                              _open = null;
                              _composing = [plan.id];
                            }),
                            onConfront: _isTrace(plan)
                                ? () {
                                    setState(() => _open = null);
                                    confrontGpsLayer(
                                      ref,
                                      context,
                                      _tripId,
                                      plan.id.value,
                                    );
                                  }
                                : null,
                            onClose: () {
                              if (_open == plan.id) {
                                setState(() => _open = null);
                              }
                            },
                            onToggle: () => ref
                                .read(hiddenLayersProvider(_tripId).notifier)
                                .toggle(plan.id),
                            onMerge:
                                plans.any(
                                  (p) =>
                                      p.id == plan.mergesInto &&
                                      p.edges.length == 1,
                                )
                                ? () => _edit((s) => s.mergeLayer(plan.id))
                                : null,
                            onDelete: () => _edit((s) => s.dropPlan(plan.id)),
                          ),
                        );
                      },
                    ),
                  ),
                  // La route, calque 0 : toujours en bas, verrouillée. Les
                  // autres calques s'y accrochent et s'y fondent.
                  if (hasRoute) ...[
                    const Divider(height: 1, indent: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: _LayerEntry(
                        rank: 0,
                        name: 'Route',
                        attachment: 'Le tracé retenu du voyage, verrouillé',
                        mobility: null,
                        base: true,
                        open: _open == _route,
                        visible: true,
                        onTap: () => setState(
                          () => _open = _open == _route ? null : _route,
                        ),
                        onClose: () {
                          if (_open == _route) setState(() => _open = null);
                        },
                        onToggle: null,
                        onMerge: null,
                        onDelete: null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une trace GPS : un calque d'une ligne, enregistré par la géolocalisation.
bool _isTrace(StoredSketch plan) =>
    plan.edges.length == 1 &&
    plan.edges.single.sources.any((s) => s.value == GeometrySource.gpsRecorded);

/// Un calque de la barre : son icône et, ouverte, sa fiche à sa gauche.
class _LayerEntry extends StatefulWidget {
  const _LayerEntry({
    required this.rank,
    required this.name,
    required this.attachment,
    required this.mobility,
    required this.base,
    this.source,
    this.temporary = false,
    this.composite = false,
    this.followed = false,
    this.onFollow,
    this.picked,
    this.pieces,
    this.onCompose,
    this.onConfront,
    required this.open,
    required this.visible,
    required this.onTap,
    required this.onClose,
    required this.onToggle,
    this.onApply,
    required this.onMerge,
    required this.onDelete,
  });

  final int rank;
  final String name;
  final String attachment;
  final MobilityType? mobility;

  /// Comment sa ligne a été faite : à la main, recalée, calculée, au GPS.
  final GeometrySource? source;

  /// La route : couleur primaire, et rien à masquer, fondre ni supprimer.
  final bool base;

  /// Un calque qui n'existe pas encore : le recalage proposé par la baguette.
  final bool temporary;

  /// Un calque composé de plusieurs autres.
  final bool composite;

  /// L'itinéraire suivi du voyage.
  final bool followed;

  /// Le suivre, ou ne plus le suivre.
  final VoidCallback? onFollow;

  /// Son rang dans la composition en cours de choix, s'il y est.
  final int? picked;

  /// Les morceaux d'un calque composé, pour sa fiche.
  final Widget? pieces;

  /// Ouvre une composition qui part de ce calque.
  final VoidCallback? onCompose;

  /// Confronte cette trace GPS à l'itinéraire suivi.
  final VoidCallback? onConfront;
  final bool open;
  final bool visible;
  final VoidCallback onTap;

  /// La fiche perd la main : touche ailleurs, souris qui s'en va.
  final VoidCallback onClose;
  final VoidCallback? onToggle;

  /// Null : ce calque ne tient pas au même calque par ses deux bouts.
  final VoidCallback? onMerge;
  final VoidCallback? onDelete;

  /// Pose le calque temporaire pour de bon.
  final VoidCallback? onApply;

  @override
  State<_LayerEntry> createState() => _LayerEntryState();
}

class _LayerEntryState extends State<_LayerEntry> {
  final _portal = OverlayPortalController();
  final _group = Object();

  /// Le portail reste montré : la fiche, elle, n'y est que si le calque est
  /// ouvert. Le montrer ou le cacher pendant un build est interdit.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _portal.show();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = widget.base
        ? scheme.primary
        : widget.mobility == null
        ? scheme.onSurfaceVariant
        : MobilityAppearances.of(widget.mobility).color;

    return TapRegion(
      groupId: _group,
      onTapOutside: (_) => widget.onClose(),
      // La fiche va dans l'overlay de l'écran, pas dans celui de la liste
      // rangeable, qui n'a que la largeur de la barre. Elle se cale à gauche
      // de l'icône, centrée sur elle.
      child: OverlayPortal.overlayChildLayoutBuilder(
        overlayLocation: OverlayChildLocation.rootOverlay,
        controller: _portal,
        overlayChildBuilder: (_, info) {
          if (!widget.open) return const SizedBox.shrink();
          final icon = MatrixUtils.transformRect(
            info.childPaintTransform,
            Offset.zero & info.childSize,
          );
          return Stack(
            children: [
              Positioned(
                right: info.overlaySize.width - icon.left + 10,
                top: icon.center.dy - 40,
                height: 80,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TapRegion(
                    groupId: _group,
                    child: MouseRegion(
                      onExit: (_) => widget.onClose(),
                      child: _LayerCard(
                        name: widget.name,
                        attachment: widget.attachment,
                        visible: widget.visible,
                        onToggle: widget.onToggle,
                        onApply: widget.onApply,
                        onCompose: widget.onCompose,
                        onConfront: widget.onConfront,
                        onFollow: widget.onFollow,
                        followed: widget.followed,
                        pieces: widget.pieces,
                        onMerge: widget.onMerge,
                        onDelete: widget.onDelete,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        // Son propre Material : l'encre suit l'icône quand on la fait
        // glisser hors de la barre.
        child: Material(
          type: MaterialType.transparency,
          child: Tooltip(
            message: widget.name,
            child: InkResponse(
              onTap: widget.onTap,
              radius: 18,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Center(
                  child: _LayerIcon(
                    rank: widget.rank,
                    color: widget.visible
                        ? color
                        : color.withValues(alpha: 0.3),
                    selected: widget.open || widget.picked != null,
                    mobility: widget.base ? null : widget.mobility,
                    source: widget.base ? null : widget.source,
                    temporary: widget.temporary,
                    composite: widget.composite,
                    followed: widget.followed,
                    picked: widget.picked,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// L'icône d'un calque : sa mobilité (une feuille si elle n'est pas dite, ou
/// pour la route et un composé), la façon dont il a été tracé en pastille en
/// bas à droite, son numéro en bas à gauche.
class _LayerIcon extends StatelessWidget {
  const _LayerIcon({
    required this.rank,
    required this.color,
    required this.selected,
    this.mobility,
    this.source,
    this.temporary = false,
    this.composite = false,
    this.followed = false,
    this.picked,
  });

  final int rank;
  final Color color;
  final bool selected;

  /// Sa mobilité ; null ou non déclarée : la feuille.
  final MobilityType? mobility;

  /// Comment il a été tracé ; null : rien à dire (route, composé).
  final GeometrySource? source;

  /// Un calque composé : la pile pleine, et une chaîne.
  final bool composite;

  /// L'itinéraire suivi : un drapeau.
  final bool followed;

  /// Le rang dans la composition en cours de choix.
  final int? picked;

  /// Le recalage : l'icône de son calque, pâlie, avec la baguette.
  final bool temporary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: selected ? scheme.secondaryContainer : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 2,
            top: 2,
            child: Icon(
              composite
                  ? Icons.layers
                  : mobility == null || mobility == MobilityType.unknown
                  ? Icons.layers_outlined
                  : mobility!.display.icon,
              size: 20,
              color: temporary ? color.withValues(alpha: 0.45) : color,
            ),
          ),
          if (_sourceIcon(source) case final icon? when !composite)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 0.8),
                ),
                child: Icon(icon, size: 9, color: color),
              ),
            ),
          if (composite)
            Positioned(
              left: 0,
              top: 0,
              child: Icon(
                followed ? Icons.flag : Icons.link,
                size: 13,
                color: followed ? scheme.primary : color,
              ),
            ),
          if (picked != null)
            Positioned(
              right: 0,
              top: 0,
              child: CircleAvatar(
                radius: 7,
                backgroundColor: scheme.primary,
                child: Text(
                  '$picked',
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (temporary)
            Positioned(
              left: 0,
              top: 0,
              child: Icon(
                Icons.auto_fix_high,
                size: 13,
                color: Colors.deepPurple.shade400,
              ),
            ),
          Positioned(
            left: 1,
            bottom: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La façon dont une ligne a été tracée, en pastille.
IconData? _sourceIcon(GeometrySource? source) => switch (source) {
  GeometrySource.drawn => Icons.gesture,
  GeometrySource.matched => Icons.alt_route,
  GeometrySource.computed => Icons.directions,
  GeometrySource.gpsRecorded => Icons.gps_fixed,
  null => null,
};

/// La fiche d'un calque, ouverte à côté de la barre.
class _LayerCard extends StatelessWidget {
  const _LayerCard({
    required this.name,
    required this.attachment,
    required this.visible,
    required this.onToggle,
    required this.onMerge,
    required this.onDelete,
    this.onApply,
    this.onCompose,
    this.onConfront,
    this.onFollow,
    this.followed = false,
    this.pieces,
  });

  final String name;
  final String attachment;
  final bool visible;
  final VoidCallback? onToggle;
  final VoidCallback? onMerge;
  final VoidCallback? onDelete;
  final VoidCallback? onApply;
  final VoidCallback? onCompose;
  final VoidCallback? onConfront;
  final VoidCallback? onFollow;
  final bool followed;
  final Widget? pieces;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 4,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.labelLarge),
                Text(attachment, style: theme.textTheme.bodySmall),
                if (pieces != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: pieces,
                  ),
              ],
            ),
            const SizedBox(width: 4),
            if (onFollow != null)
              IconButton(
                tooltip: followed
                    ? 'Ne plus suivre cet itinéraire'
                    : 'Suivre cet itinéraire',
                icon: Icon(followed ? Icons.flag : Icons.outlined_flag),
                onPressed: onFollow,
              ),
            if (onCompose != null)
              IconButton(
                tooltip: 'Composer à partir de ce calque',
                icon: const Icon(Icons.add_link),
                onPressed: onCompose,
              ),
            if (onConfront != null)
              IconButton(
                tooltip: "Confronter à l'itinéraire suivi",
                icon: const Icon(Icons.gps_fixed),
                onPressed: onConfront,
              ),
            if (onApply != null)
              IconButton(
                tooltip: 'Appliquer le recalage',
                icon: const Icon(Icons.auto_fix_high),
                onPressed: onApply,
              ),
            if (onToggle == null && onDelete == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.lock_outline, size: 20),
              ),
            if (onToggle != null)
              IconButton(
                tooltip: visible ? 'Masquer' : 'Afficher',
                icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
                onPressed: onToggle,
              ),
            if (onMerge != null)
              IconButton(
                tooltip: 'Fusionner dans le calque auquel il tient',
                icon: const Icon(Icons.merge),
                onPressed: onMerge,
              ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
