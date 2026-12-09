import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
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

  void _reorder(List<StoredSketch> layers, int from, int to) {
    final ids = [for (final l in layers) l.id];
    final id = ids.removeAt(from);
    ids.insert(to, id);
    ref.read(layerOrderProvider(_tripId).notifier).set(ids);
  }

  @override
  Widget build(BuildContext context) {
    final plans = ref.watch(storedSketchesProvider(_tripId)).value ?? const [];
    final layers = orderedLayers(plans, ref.watch(layerOrderProvider(_tripId)));
    // Le numéro d'un calque suit sa naissance, pas sa place : il ne change
    // pas quand on le range.
    final born = [...plans]..sort((a, b) => a.id.value.compareTo(b.id.value));
    String nameOf(StoredSketch p) => p.title ?? 'Calque ${born.indexOf(p) + 1}';
    final hidden = ref.watch(hiddenLayersProvider(_tripId));
    final hasRoute =
        ref.watch(routeStoreProvider(_tripId)).route?.current != null;
    final scheme = Theme.of(context).colorScheme;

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
                  ),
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
                        final plan = layers[i];
                        return ReorderableDragStartListener(
                          key: ValueKey(plan.id),
                          index: i,
                          child: _LayerEntry(
                            rank: born.indexOf(plan) + 1,
                            name: nameOf(plan),
                            attachment: attachment(plan),
                            mobility:
                                plan.edges.firstOrNull?.mobilities.first.value,
                            open: _open == plan.id,
                            base: false,
                            visible: !hidden.contains(plan.id),
                            onTap: () => setState(
                              () => _open = _open == plan.id ? null : plan.id,
                            ),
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

/// Un calque de la barre : son icône et, ouverte, sa fiche à sa gauche.
class _LayerEntry extends StatefulWidget {
  const _LayerEntry({
    required this.rank,
    required this.name,
    required this.attachment,
    required this.mobility,
    required this.base,
    this.temporary = false,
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

  /// La route : couleur primaire, et rien à masquer, fondre ni supprimer.
  final bool base;

  /// Un calque qui n'existe pas encore : le recalage proposé par la baguette.
  final bool temporary;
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
                    selected: widget.open,
                    temporary: widget.temporary,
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

/// L'icône d'un calque : une feuille, son numéro en bas à gauche.
class _LayerIcon extends StatelessWidget {
  const _LayerIcon({
    required this.rank,
    required this.color,
    required this.selected,
    this.temporary = false,
  });

  final int rank;
  final Color color;
  final bool selected;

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
              Icons.layers_outlined,
              size: 20,
              color: temporary ? color.withValues(alpha: 0.45) : color,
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
  });

  final String name;
  final String attachment;
  final bool visible;
  final VoidCallback? onToggle;
  final VoidCallback? onMerge;
  final VoidCallback? onDelete;
  final VoidCallback? onApply;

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
              ],
            ),
            const SizedBox(width: 4),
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
