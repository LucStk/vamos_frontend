import 'dart:async';

import 'package:domain_core/domain_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart' hide Overlay;
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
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
/// du dessus en haut au dessous en bas. La route n'en est pas un : c'est ce
/// que la poignée de fin de route a parcouru sur eux.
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
  /// Le calque dont la fiche est ouverte : un id de calque, ou [_match].
  Object? _open;

  /// Le recalage en cours, calque temporaire, en clé de [_open].
  static const _match = #match;

  /// Les calques choisis pour une composition, dans l'ordre ; null hors du
  /// mode composition.
  List<Id<StoredSketch>>? _composing;

  /// Les dossiers repliés : leurs calques ne sont pas montrés dessous.
  final _collapsed = <String>{};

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

  /// Range les lignes de la barre : un dossier déplié emmène ses calques.
  /// Un calque ne quitte pas son dossier en glissant : on l'en sort depuis
  /// sa fiche.
  void _reorder(List<Object> rows, List<Object> layers, int from, int to) {
    final moved = rows[from];
    var length = 1;
    if (moved is LayerFolder && !_collapsed.contains(moved.id)) {
      while (from + length < rows.length &&
          moved.layers.contains(_rowId(rows[from + length]))) {
        length++;
      }
    }
    final block = rows.sublist(from, from + length);
    final rest = [...rows]..removeRange(from, from + length);
    final at = (to > from ? to - (length - 1) : to).clamp(0, rest.length);
    rest.insertAll(at, block);
    final ids = [
      for (final row in rest)
        if (row is LayerFolder) ...[
          if (_collapsed.contains(row.id))
            for (final l in layers)
              if (row.layers.contains(_idOf(l))) _idOf(l),
        ] else
          _idOf(row),
    ];
    ref.read(layerEditorProvider(_tripId)).reorder(ids);
  }

  /// L'id d'une ligne de la barre : dossier, esquisse ou composition.
  static String _rowId(Object row) => row is LayerFolder ? row.id : _idOf(row);

  /// Les lignes de la barre : chaque dossier à la place de son premier
  /// calque, ses calques dessous s'il est déplié ; un dossier vide en haut.
  List<Object> _rows(List<Object> layers, List<LayerFolder> folders) {
    final present = {for (final l in layers) _idOf(l)};
    final folderOf = {
      for (final f in folders)
        for (final id in f.layers) id: f,
    };
    final shown = <String>{};
    return [
      for (final f in folders)
        if (!f.layers.any(present.contains)) f,
      for (final l in layers)
        if (folderOf[_idOf(l)] case final f?) ...[
          if (shown.add(f.id)) ...[
            f,
            if (!_collapsed.contains(f.id))
              for (final m in layers)
                if (folderOf[_idOf(m)]?.id == f.id) m,
          ],
        ] else
          l,
    ];
  }

  /// Le menu « Ranger dans un dossier » d'un calque, ouvert en [at].
  Future<void> _fileMenu(
    String layer,
    RelativeRect at,
    List<LayerFolder> folders,
    String Function(LayerFolder) nameOf,
  ) async {
    final editor = ref.read(layerEditorProvider(_tripId));
    final current = editor.folderOf(layer)?.id;
    const create = '\u0000nouveau';
    const out = '\u0000sortir';
    final choice = await showMenu<String>(
      context: context,
      position: at,
      items: [
        for (final f in folders)
          if (f.id != current)
            PopupMenuItem(
              value: f.id,
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.folder_outlined),
                title: Text(nameOf(f)),
              ),
            ),
        const PopupMenuItem(
          value: create,
          child: ListTile(
            dense: true,
            leading: Icon(Icons.create_new_folder_outlined),
            title: Text('Nouveau dossier'),
          ),
        ),
        if (current != null)
          const PopupMenuItem(
            value: out,
            child: ListTile(
              dense: true,
              leading: Icon(Icons.drive_file_move_rtl_outlined),
              title: Text('Sortir du dossier'),
            ),
          ),
      ],
    );
    if (!mounted || choice == null) return;
    setState(() => _open = null);
    switch (choice) {
      case create:
        editor.createFolder([layer]);
      case out:
        editor.fileInto(layer, null);
      default:
        editor.fileInto(layer, choice);
    }
  }

  /// Demande un nom pour le dossier [folder].
  Future<void> _renameFolder(LayerFolder folder, String name) async {
    final field = TextEditingController(text: folder.title ?? '');
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nommer le dossier'),
        content: TextField(
          controller: field,
          autofocus: true,
          decoration: InputDecoration(hintText: name),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(field.text),
            child: const Text('Nommer'),
          ),
        ],
      ),
    );
    field.dispose();
    if (!mounted || title == null) return;
    ref.read(layerEditorProvider(_tripId)).renameFolder(folder.id, title);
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
  void _compose() {
    final refusal = ref.read(layerEditorProvider(_tripId)).compose(_composing!);
    if (refusal != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(switch (refusal) {
            CompositionRefusal.tooFew => 'Choisissez au moins deux calques.',
            CompositionRefusal.notChained =>
              "Ces calques ne se suivent pas bout à bout : l'un d'eux part "
                  "peut-être du milieu d'un autre.",
          }),
        ),
      );
      return;
    }
    setState(() => _composing = null);
  }

  /// Fait de [composition] l'itinéraire suivi, ou ne suit plus rien s'il
  /// l'était déjà.
  void _follow(StoredComposition composition) => ref
      .read(layerEditorProvider(_tripId))
      .follow(composition.followed ? null : composition.id);

  void _dropComposition(StoredComposition composition) {
    setState(() => _open = null);
    ref.read(layerEditorProvider(_tripId)).dropComposition(composition.id);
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
    final folders = ref.watch(layerFoldersProvider(_tripId));
    final rows = _rows(layers, folders);
    String folderName(LayerFolder f) =>
        f.title ?? 'Dossier ${folders.indexOf(f) + 1}';
    final inFolder = {for (final f in folders) ...f.layers};
    void fileMenu(String layer, RelativeRect at) =>
        _fileMenu(layer, at, folders, folderName);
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

    // Le recalage du tracé en cours, tant que le crayon est en main : un
    // calque temporaire, qu'on fusionne dans le tracé depuis sa fiche.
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

    // Le calque désigné sur la carte, ou celui que le crayon redessine : la
    // barre le montre comme tel.
    final selectedPlan = switch (ref.watch(modeSelectionProvider)) {
      MapPlanEdge(:final planId) => planId,
      _ => pencil == null ? null : sourceId,
    };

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
                      onPressed: _compose,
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
                        attachment: 'Temporaire : à fusionner dans le tracé',
                        mobility:
                            source?.edges.firstOrNull?.mobilities.first.value,
                        source: GeometrySource.matched,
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
                        onDelete: null,
                      ),
                    ),
                  Flexible(
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: rows.length,
                      onReorderItem: (from, to) =>
                          _reorder(rows, layers, from, to),
                      itemBuilder: (context, i) {
                        final layer = rows[i];
                        if (layer is LayerFolder) {
                          final members = [
                            for (final id in layer.layers)
                              if (layers.any((l) => _idOf(l) == id)) id,
                          ];
                          final expanded = !_collapsed.contains(layer.id);
                          return ReorderableDragStartListener(
                            key: ValueKey(layer.id),
                            index: i,
                            child: _LayerEntry(
                              rank: folders.indexOf(layer) + 1,
                              name: folderName(layer),
                              attachment: switch (members.length) {
                                0 => 'Dossier vide',
                                1 => '1 calque',
                                final n => '$n calques',
                              },
                              mobility: null,
                              folder: true,
                              expanded: expanded,
                              open: _open == layer.id,
                              visible: members.any(
                                (id) => !hidden.contains(Id<StoredSketch>(id)),
                              ),
                              onTap: composing != null
                                  ? () {}
                                  : () => setState(
                                      () => _open = _open == layer.id
                                          ? null
                                          : layer.id,
                                    ),
                              onClose: () {
                                if (_open == layer.id) {
                                  setState(() => _open = null);
                                }
                              },
                              onExpand: () => setState(
                                () => expanded
                                    ? _collapsed.add(layer.id)
                                    : _collapsed.remove(layer.id),
                              ),
                              onRename: () {
                                setState(() => _open = null);
                                _renameFolder(layer, folderName(layer));
                              },
                              onToggle: members.isEmpty
                                  ? null
                                  : () => ref
                                        .read(layerEditorProvider(_tripId))
                                        .toggleFolderHidden(layer.id),
                              onDelete: () {
                                setState(() => _open = null);
                                ref
                                    .read(layerEditorProvider(_tripId))
                                    .dropFolder(layer.id);
                              },
                            ),
                          );
                        }
                        final nested = inFolder.contains(_idOf(layer));
                        if (layer is StoredComposition) {
                          return ReorderableDragStartListener(
                            key: ValueKey(layer.id),
                            index: i,
                            child: _LayerEntry(
                              nested: nested,
                              onFile: (at) => fileMenu(layer.id.value, at),
                              rank: composedBorn.indexOf(layer) + 1,
                              name: compositionName(layer),
                              attachment: layer.followed
                                  ? 'Itinéraire suivi : la route avance sur lui'
                                  : '${layer.pieces.length} calques bout à bout',
                              followed: layer.followed,
                              onFollow: () => _follow(layer),
                              pieces: piecesOf(layer),
                              mobility: null,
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
                            nested: nested,
                            onFile: (at) => fileMenu(plan.id.value, at),
                            picked: pickedAt == null || pickedAt < 0
                                ? null
                                : pickedAt + 1,
                            rank: born.indexOf(plan) + 1,
                            highlighted: selectedPlan == plan.id,
                            name: nameOf(plan),
                            attachment: 'Ligne libre',
                            mobility:
                                plan.edges.firstOrNull?.mobilities.first.value,
                            source: plan.edges.firstOrNull?.sources.first.value,
                            open: _open == plan.id,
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
                                .read(layerEditorProvider(_tripId))
                                .toggleHidden(plan.id.value),
                            onDelete: () => _edit((s) => s.dropPlan(plan.id)),
                          ),
                        );
                      },
                    ),
                  ),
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
    this.source,
    this.temporary = false,
    this.composite = false,
    this.followed = false,
    this.onFollow,
    this.picked,
    this.highlighted = false,
    this.pieces,
    this.onCompose,
    this.onConfront,
    this.folder = false,
    this.expanded = false,
    this.nested = false,
    this.onExpand,
    this.onRename,
    this.onFile,
    required this.open,
    required this.visible,
    required this.onTap,
    required this.onClose,
    required this.onToggle,
    this.onApply,
    required this.onDelete,
  });

  final int rank;
  final String name;
  final String attachment;
  final MobilityType? mobility;

  /// Comment sa ligne a été faite : à la main, recalée, calculée, au GPS.
  final GeometrySource? source;

  /// Un calque qui n'existe pas encore : le recalage proposé du tracé.
  final bool temporary;

  /// Un calque composé de plusieurs autres.
  final bool composite;

  /// L'itinéraire suivi du voyage.
  final bool followed;

  /// Le suivre, ou ne plus le suivre.
  final VoidCallback? onFollow;

  /// Son rang dans la composition en cours de choix, s'il y est.
  final int? picked;

  /// Désigné sur la carte, ou redessiné au crayon.
  final bool highlighted;

  /// Les morceaux d'un calque composé, pour sa fiche.
  final Widget? pieces;

  /// Ouvre une composition qui part de ce calque.
  final VoidCallback? onCompose;

  /// Confronte cette trace GPS à l'itinéraire suivi.
  final VoidCallback? onConfront;

  /// Un dossier de calques, et s'il est déplié.
  final bool folder;
  final bool expanded;

  /// Un calque rangé dans un dossier, montré sous lui.
  final bool nested;

  /// Déplie ou replie le dossier.
  final VoidCallback? onExpand;

  /// Nomme le dossier.
  final VoidCallback? onRename;

  /// Ouvre, en ce lieu de l'écran, le menu qui range le calque dans un
  /// dossier.
  final void Function(RelativeRect at)? onFile;
  final bool open;
  final bool visible;
  final VoidCallback onTap;

  /// La fiche perd la main : touche ailleurs, souris qui s'en va.
  final VoidCallback onClose;
  final VoidCallback? onToggle;

  /// Null : ce calque ne tient pas au même calque par ses deux bouts.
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
    final color = widget.mobility == null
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
                        expanded: widget.expanded,
                        onExpand: widget.onExpand,
                        onRename: widget.onRename,
                        onFile: widget.onFile,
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
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                // Sous son dossier : un filet à gauche le rattache à lui.
                decoration: widget.nested
                    ? BoxDecoration(
                        border: Border(
                          left: BorderSide(color: scheme.outline, width: 2),
                        ),
                      )
                    : null,
                child: Center(
                  child: _LayerIcon(
                    rank: widget.rank,
                    color: widget.visible
                        ? color
                        : color.withValues(alpha: 0.3),
                    selected: widget.open || widget.picked != null,
                    highlighted: widget.highlighted,
                    mobility: widget.mobility,
                    source: widget.source,
                    temporary: widget.temporary,
                    composite: widget.composite,
                    folder: widget.folder,
                    expanded: widget.expanded,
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
    this.highlighted = false,
    this.mobility,
    this.source,
    this.temporary = false,
    this.composite = false,
    this.folder = false,
    this.expanded = false,
    this.followed = false,
    this.picked,
  });

  final int rank;
  final Color color;
  final bool selected;

  /// Un dossier : un classeur, ouvert s'il est déplié.
  final bool folder;
  final bool expanded;

  /// Le calque désigné sur la carte : un liseré de sa couleur.
  final bool highlighted;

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
        color: selected || highlighted ? scheme.secondaryContainer : null,
        borderRadius: BorderRadius.circular(8),
        border: highlighted ? Border.all(color: color, width: 2) : null,
      ),
      child: Stack(
        children: [
          Positioned(
            right: 2,
            top: 2,
            child: Icon(
              folder
                  ? expanded
                        ? Icons.folder_open
                        : Icons.folder
                  : composite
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
    required this.onDelete,
    this.onApply,
    this.onCompose,
    this.onConfront,
    this.onFollow,
    this.followed = false,
    this.pieces,
    this.expanded = false,
    this.onExpand,
    this.onRename,
    this.onFile,
  });

  final String name;
  final String attachment;
  final bool visible;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;
  final VoidCallback? onApply;
  final VoidCallback? onCompose;
  final VoidCallback? onConfront;
  final VoidCallback? onFollow;
  final bool followed;
  final Widget? pieces;
  final bool expanded;
  final VoidCallback? onExpand;
  final VoidCallback? onRename;
  final void Function(RelativeRect at)? onFile;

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
            if (onExpand != null)
              IconButton(
                tooltip: expanded ? 'Replier' : 'Déplier',
                icon: Icon(expanded ? Icons.unfold_less : Icons.unfold_more),
                onPressed: onExpand,
              ),
            if (onRename != null)
              IconButton(
                tooltip: 'Nommer',
                icon: const Icon(Icons.edit_outlined),
                onPressed: onRename,
              ),
            if (onFile case final onFile?)
              Builder(
                builder: (button) => IconButton(
                  tooltip: 'Ranger dans un dossier',
                  icon: const Icon(Icons.drive_file_move_outlined),
                  onPressed: () => onFile(_placeOf(button)),
                ),
              ),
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
                tooltip: 'Fusionner avec le tracé',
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

/// La place de [context] à l'écran, pour y ouvrir un menu.
RelativeRect _placeOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  final screen =
      Overlay.of(context, rootOverlay: true).context.findRenderObject()!
          as RenderBox;
  return RelativeRect.fromRect(
    Rect.fromPoints(
      box.localToGlobal(Offset.zero, ancestor: screen),
      box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: screen),
    ),
    Offset.zero & screen.size,
  );
}
