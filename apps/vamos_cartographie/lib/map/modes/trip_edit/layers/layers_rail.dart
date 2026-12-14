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

/// Les calques du voyage, dans une barre horizontale posée au-dessus de la
/// boîte à outils, du dessus à gauche au dessous à droite. Son symbole est
/// sur son bord. La route n'est pas un calque : c'est ce que la poignée de
/// fin de route a parcouru sur eux.
///
/// La barre est un arbre : un dossier ou un assemblage se déplie d'un
/// toucher, et montre ses calques à sa suite, soulignés. Une icône glisse dès
/// qu'on la prend, pour ranger les calques ; posée juste après un dossier
/// déplié ou parmi ses calques, elle y entre ; posée ailleurs, elle en sort.
///
/// Toucher un calque ouvre sa fiche au-dessus de lui : son nom et ce qui
/// n'appartient qu'à lui. Un appui long le sélectionne : une case paraît sur
/// chaque icône, et une barre d'options au-dessus de celle des calques
/// agit sur toute la sélection (supprimer, fusionner, ranger dans un
/// dossier, assembler, masquer). Pendant que la carte bouge, la barre
/// s'efface presque.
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
  /// La ligne dont la fiche est ouverte : la clé d'une ligne de la barre,
  /// ou [_match].
  Object? _open;

  /// Le recalage en cours, calque temporaire, en clé de [_open].
  static const _match = '#match';

  /// Les dossiers et les assemblages dépliés, par clé de ligne. Repliés
  /// d'abord.
  final _expanded = <String>{};

  /// Ceux qui se replient : leurs calques sont encore là, le temps de
  /// disparaître.
  final _folding = <String>{};

  /// Les lignes sélectionnées, par clé, dans l'ordre où on les a prises ;
  /// null hors sélection.
  List<String>? _selected;

  /// Pendant un glisser : la ligne survolée en son milieu, qui recevra ce
  /// qu'on tient ([_over], une clé), ou l'espace ouvert pour l'accueillir
  /// ([_gapAt], l'index de la ligne qui le suit).
  String? _over;
  int? _gapAt;

  /// Les places des lignes à l'écran au début du glisser, dans l'ordre.
  List<Rect> _places = const [];

  /// Une clé par ligne, pour retrouver sa place.
  final _placeKeys = <String, GlobalKey>{};

  GlobalKey _placeKey(String key) => _placeKeys[key] ??= GlobalKey();

  /// Relève la place de chaque ligne de [rows], telles qu'elles sont.
  void _measure(List<_Row> rows) {
    _places = [
      for (final r in rows)
        switch (_placeKeys[r.key]?.currentContext?.findRenderObject()) {
          final RenderBox box => box.localToGlobal(Offset.zero) & box.size,
          _ => Rect.zero,
        },
    ];
  }

  void _hover({required String? over, required int? gap}) {
    if (over == _over && gap == _gapAt) return;
    setState(() {
      _over = over;
      _gapAt = gap;
    });
  }

  /// La carte bouge sous la main de l'utilisateur.
  bool _moving = false;
  StreamSubscription<MapEvent>? _events;
  Timer? _still;

  TripId get _tripId => widget.tripId;

  LayerEditor get _layers => ref.read(layerEditorProvider(_tripId));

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

  void _say(String message) => ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(message)));

  /// L'id brut d'un calque de la barre : esquisse ou assemblage.
  static String _idOf(Object layer) => switch (layer) {
    StoredSketch p => p.id.value,
    StoredComposition c => c.id.value,
    _ => throw ArgumentError(layer),
  };

  // --- L'arbre --------------------------------------------------------------

  /// L'arbre de la barre, tout déplié : les dossiers (à la place de leur
  /// premier calque ; vides, en tête), les assemblages, les calques. Sous un
  /// dossier, ses calques ; sous un assemblage, les calques qu'il met à la
  /// suite, qui ne sont montrés que là.
  List<_Row> _tree(
    List<Object> layers,
    List<LayerFolder> folders,
    List<StoredComposition> compositions,
  ) {
    final byId = {for (final l in layers) _idOf(l): l};
    final composed = {
      for (final c in compositions)
        for (final p in c.pieces) p.layer.value,
    };
    bool shownAtTop(Object l) =>
        !(l is StoredSketch && composed.contains(l.id.value));
    final folderOf = {
      for (final f in folders)
        for (final id in f.layers)
          if (byId[id] case final l? when shownAtTop(l)) id: f,
    };
    final rows = <_Row>[];
    void add(Object item, int depth, String parent, Object? within) {
      final key = '$parent/${item is LayerFolder ? item.id : _idOf(item)}';
      rows.add((item: item, depth: depth, key: key, parent: within));
      if (item is LayerFolder) {
        for (final l in layers) {
          if (folderOf[_idOf(l)]?.id == item.id) {
            add(l, depth + 1, key, item);
          }
        }
      } else if (item is StoredComposition) {
        for (final p in item.pieces) {
          if (byId[p.layer.value] case final l?) add(l, depth + 1, key, item);
        }
      }
    }

    for (final f in folders) {
      if (!folderOf.values.contains(f)) add(f, 0, '', null);
    }
    final shown = <String>{};
    for (final l in layers) {
      if (!shownAtTop(l)) continue;
      if (folderOf[_idOf(l)] case final f?) {
        if (shown.add(f.id)) add(f, 0, '', null);
      } else {
        add(l, 0, '', null);
      }
    }
    return rows;
  }

  /// Les lignes de [tree] que la barre montre : rien sous ce qui est replié.
  List<_Row> _shown(List<_Row> tree) {
    final out = <_Row>[];
    int? folded;
    for (final row in tree) {
      if (folded != null && row.depth > folded) continue;
      folded = null;
      out.add(row);
      if (row.isBranch && !_isOpen(row.key)) folded = row.depth;
    }
    return out;
  }

  /// Ce qui est sous [row] dans [tree], lui compris.
  static List<_Row> _subtree(List<_Row> tree, _Row row) {
    final start = tree.indexOf(row);
    var end = start + 1;
    while (end < tree.length && tree[end].depth > row.depth) {
      end++;
    }
    return tree.sublist(start, end);
  }

  /// [moved] peut-il être déposé dans [into], dossier ou assemblage ?
  static bool _fitsIn(_Row moved, Object into) => switch (into) {
    LayerFolder f =>
      moved.item is! LayerFolder &&
          !f.layers.contains(_idOf(moved.item)) &&
          moved.parent is! StoredComposition,
    StoredComposition c => switch (moved.item) {
      StoredSketch p => !c.uses(p.id),
      _ => false,
    },
    _ => false,
  };

  /// Dépose [moved] dans [into], dossier ou assemblage, sans changer
  /// l'ordre. Un assemblage ne le prend que s'il le touche.
  void _dropInto(_Row moved, Object into) {
    switch ((into, moved.item)) {
      case (LayerFolder f, final item):
        _layers.fileInto(_idOf(item), f.id);
      case (StoredComposition c, StoredSketch p):
        if (_layers.addToComposition(c.id, p.id) != null) {
          _say(
            "Ce calque ne touche pas l'assemblage, ni bout à bout ni à un "
            'raccord.',
          );
        }
    }
  }

  /// Dépose [moved] dans l'espace qui précède [before] (null : au bout),
  /// avec tout ce qui est sous lui. L'espace est dans [into] (un dossier ou
  /// un assemblage ouvert) ou en haut (null) : un calque d'un dossier en
  /// sort, un calque du haut entre dans le dossier. Un seul pas de
  /// l'historique.
  void _dropBefore(List<_Row> tree, _Row moved, _Row? before, Object? into) {
    final block = _subtree(tree, moved);
    // Posé parmi ce qu'il emmène : il ne bouge pas.
    if (before != null && block.contains(before)) return;
    if (into is StoredComposition) {
      if (_fitsIn(moved, into)) _dropInto(moved, into);
      return;
    }
    final others = [...tree]..removeWhere(block.contains);
    final at = before == null ? others.length : others.indexOf(before);
    others.insertAll(at < 0 ? others.length : at, block);
    final ids = <String>{
      for (final row in others)
        if (row.item is! LayerFolder) _idOf(row.item),
    }.toList();
    final folder = into is LayerFolder ? into.id : null;
    final current = switch (moved.parent) {
      LayerFolder f => f.id,
      _ => null,
    };
    final refiles =
        moved.item is! LayerFolder &&
        moved.parent is! StoredComposition &&
        folder != current;
    if (refiles) {
      _layers.place(ids, _idOf(moved.item), folder);
    } else {
      _layers.reorder(ids);
    }
  }

  /// Touche un dossier ou un assemblage : il se déplie, sa fiche s'ouvre ;
  /// ou il se replie, sa fiche se ferme.
  void _toggleBranch(String key) => setState(() {
    if (_expanded.remove(key)) {
      if (_open == key) _open = null;
      // Ses calques se replient, puis quittent la barre.
      _folding.add(key);
      Timer(_Appear.duration, () {
        if (mounted) setState(() => _folding.remove(key));
      });
    } else {
      _folding.remove(key);
      _expanded.add(key);
      _open = key;
    }
  });

  /// Un dossier ou un assemblage dont on montre les calques : déplié, ou en
  /// train de se replier.
  bool _isOpen(String key) => _expanded.contains(key) || _folding.contains(key);

  // --- La sélection -----------------------------------------------------------

  /// Un appui long : la ligne entre dans la sélection, qui commence s'il le
  /// faut.
  void _select(String key) => setState(() {
    _open = null;
    final selected = _selected ?? [];
    _selected = selected.contains(key) ? selected : [...selected, key];
  });

  /// En sélection, un toucher prend la ligne ou la lâche. La dernière lâchée
  /// ferme la sélection.
  void _toggleSelected(String key) => setState(() {
    final selected = _selected!;
    final next = selected.contains(key)
        ? [
            for (final k in selected)
              if (k != key) k,
          ]
        : [...selected, key];
    _selected = next.isEmpty ? null : next;
  });

  void _endSelection() => setState(() => _selected = null);

  /// Les lignes sélectionnées de [tree], dans l'ordre où on les a prises.
  List<_Row> _selectedRows(List<_Row> tree) => [
    for (final key in _selected ?? const <String>[])
      ?tree.where((r) => r.key == key).firstOrNull,
  ];

  /// Les calques (esquisses) que touchent [rows] : eux-mêmes, ceux de leurs
  /// dossiers et de leurs assemblages.
  static List<StoredSketch> _sketchesUnder(List<_Row> tree, List<_Row> rows) {
    final out = <String, StoredSketch>{};
    for (final row in rows) {
      for (final r in _subtree(tree, row)) {
        if (r.item case final StoredSketch p) out[p.id.value] = p;
      }
    }
    return out.values.toList();
  }

  /// Supprime [rows] : les calques, et les dossiers et assemblages avec
  /// tous leurs calques.
  void _delete(List<_Row> tree, List<_Row> rows) {
    final sketches = _sketchesUnder(tree, rows);
    for (final r in rows) {
      for (final s in _subtree(tree, r)) {
        if (s.item case final StoredComposition c) {
          _layers.dropComposition(c.id);
        }
      }
    }
    // Les dossiers vidés partent avec ce qu'ils gardaient.
    for (final r in rows) {
      if (r.item case final LayerFolder f) _layers.dropFolder(f.id);
    }
    setState(() {
      _selected = null;
      _open = null;
    });
    if (sketches.isNotEmpty) {
      _edit((s) => s.dropPlans([for (final p in sketches) p.id]));
    }
  }

  /// Masque tous les calques de [rows], ou les montre tous s'ils l'étaient.
  void _toggleHidden(List<_Row> tree, List<_Row> rows) =>
      _layers.toggleAllHidden([
        for (final p in _sketchesUnder(tree, rows)) p.id.value,
      ]);

  /// Les calques que la barre désigne sur la carte : ceux de la ligne
  /// ouverte et de la sélection. Dit à la carte après la construction.
  void _focus(List<_Row> tree) {
    final rows = [
      ..._selectedRows(tree),
      ?tree.where((r) => r.key == _open).firstOrNull,
    ];
    final focus = {for (final p in _sketchesUnder(tree, rows)) p.id};
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(layersInFocusProvider(_tripId).notifier).show(focus);
      }
    });
  }

  /// Fond les calques sélectionnés en un seul, le premier pris les
  /// recevant.
  void _mergeSelected(List<_Row> tree) {
    final sketches = [
      for (final r in _selectedRows(tree))
        if (r.item case final StoredSketch p) p,
    ];
    if (sketches.length < 2) {
      _say('Sélectionnez au moins deux calques à fusionner.');
      return;
    }
    if (mergedAll(sketches) == null) {
      _say(
        'Ces calques ne fusionnent pas : ils doivent avoir la même mobilité '
        'et se toucher bout à bout, ou l\'un être posé sur l\'autre par ses '
        'deux bouts.',
      );
      return;
    }
    _endSelection();
    _edit((s) => s.mergeAll([for (final p in sketches) p.id]));
  }

  /// Assemble les calques sélectionnés : un assemblage les met à la suite,
  /// sans les modifier.
  void _assembleSelected(List<_Row> tree) {
    final sketches = [
      for (final r in _selectedRows(tree))
        if (r.item case final StoredSketch p) p.id,
    ];
    final refusal = _layers.compose(sketches);
    if (refusal != null) {
      _say(switch (refusal) {
        CompositionRefusal.tooFew => 'Sélectionnez au moins deux calques.',
        CompositionRefusal.notChained =>
          'Ces calques ne se touchent pas, ni bout à bout ni à un '
              "raccord au milieu de l'un d'eux.",
      });
      return;
    }
    _endSelection();
  }

  /// Le menu « Ranger dans un dossier » de la sélection, ouvert en [at].
  Future<void> _fileSelected(
    List<_Row> tree,
    RelativeRect at,
    List<LayerFolder> folders,
    String Function(LayerFolder) nameOf,
  ) async {
    final ids = [
      for (final r in _selectedRows(tree))
        if (r.item is! LayerFolder) _idOf(r.item),
    ];
    if (ids.isEmpty) {
      _say('Un dossier ne se range pas dans un autre.');
      return;
    }
    const create = '\u0000nouveau';
    const out = '\u0000sortir';
    final choice = await showMenu<String>(
      context: context,
      position: at,
      items: [
        for (final f in folders)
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
        if (ids.any((id) => _layers.folderOf(id) != null))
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
    switch (choice) {
      case create:
        _layers.createFolder(ids);
      case out:
        _layers.fileAllInto(ids, null);
      default:
        _layers.fileAllInto(ids, choice);
    }
    _endSelection();
  }

  // --- Les fiches -------------------------------------------------------------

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
    _layers.renameFolder(folder.id, title);
  }

  /// Fait de [composition] l'itinéraire suivi, ou ne suit plus rien s'il
  /// l'était déjà.
  void _follow(StoredComposition composition) =>
      _layers.follow(composition.followed ? null : composition.id);

  /// Défait l'assemblage : ses calques restent, tels quels.
  void _disassemble(StoredComposition composition) {
    setState(() => _open = null);
    _layers.dropComposition(composition.id);
  }

  void _close(String key) {
    if (_open == key) setState(() => _open = null);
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
    final tree = _tree(layers, folders, compositions);
    final rows = _shown(tree);
    final selected = _selected;
    String folderName(LayerFolder f) =>
        f.title ?? 'Dossier ${folders.indexOf(f) + 1}';
    final composedBorn = [...compositions]
      ..sort((a, b) => a.id.value.compareTo(b.id.value));
    // Le numéro d'un calque suit sa naissance, pas sa place : il ne change
    // pas quand on le range.
    final born = [...plans]..sort((a, b) => a.id.value.compareTo(b.id.value));
    String nameOf(StoredSketch p) => p.title ?? 'Calque ${born.indexOf(p) + 1}';
    String compositionName(StoredComposition c) =>
        c.title ?? 'Assemblage ${composedBorn.indexOf(c) + 1}';
    final hidden = ref.watch(hiddenLayersProvider(_tripId));
    bool anyShown(Iterable<String> ids) =>
        ids.any((id) => !hidden.contains(Id<StoredSketch>(id)));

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

    // Les groupes ouverts : un fond grisé, d'autant plus soutenu qu'il est
    // profond, va du dossier ou de l'assemblage à son dernier calque.
    int level(_Row r) => r.depth + (r.isBranch && _isOpen(r.key) ? 1 : 0);
    final levels = [for (final r in rows) level(r)];

    /// Ce qu'on lâche dans l'espace avant la ligne [i] ([i] == rows.length :
    /// au bout). Dans un groupe ouvert : juste après lui, ou entre deux de
    /// ses calques.
    void dropAt(int i, _Row moved) {
      final previous = i > 0 ? rows[i - 1] : null;
      final next = i < rows.length ? rows[i] : null;
      final Object? into = switch (previous) {
        final p? when p.isBranch && _isOpen(p.key) => p.item,
        final p? when p.depth > 0 && next?.parent == p.parent => p.parent,
        _ => null,
      };
      _dropBefore(tree, moved, next, into);
    }

    Widget entryOf(_Row row, int i) {
      final layer = row.item;
      final key = row.key;
      final checked = selected?.contains(key);
      final shade = levels[i];
      final group = (
        shade: shade,
        opens: shade > (i > 0 ? levels[i - 1] : 0),
        closes: shade > (i + 1 < rows.length ? levels[i + 1] : 0),
      );
      void delete() => _delete(tree, [row]);
      void toggle() => _toggleHidden(tree, [row]);
      VoidCallback tap(VoidCallback normal) =>
          selected != null ? () => _toggleSelected(key) : normal;

      final Widget entry;
      switch (layer) {
        case LayerFolder():
          final members = [
            for (final p in _sketchesUnder(tree, [row])) p.id.value,
          ];
          entry = _LayerEntry(
            rank: folders.indexOf(layer) + 1,
            name: folderName(layer),
            attachment: switch (members.length) {
              0 => 'Dossier vide',
              1 => '1 calque',
              final n => '$n calques',
            },
            mobility: null,
            folder: true,
            expanded: _isOpen(key),
            group: group,
            checked: checked,
            open: _open == key,
            visible: members.isEmpty || anyShown(members),
            onDelete: delete,
            onToggle: members.isEmpty ? null : toggle,
            onTap: tap(() => _toggleBranch(key)),
            onLongPress: () => _select(key),
            onClose: () => _close(key),
            onRename: () {
              setState(() => _open = null);
              _renameFolder(layer, folderName(layer));
            },
          );
        case StoredComposition():
          final pieces = [for (final p in layer.pieces) p.layer.value];
          entry = _LayerEntry(
            rank: composedBorn.indexOf(layer) + 1,
            name: compositionName(layer),
            attachment: layer.followed
                ? 'Itinéraire suivi : la route avance sur lui'
                : 'Assemblage de ${layer.pieces.length} calques, sans les '
                      'modifier',
            followed: layer.followed,
            onFollow: () => _follow(layer),
            onDisassemble: () => _disassemble(layer),
            mobility: null,
            composite: true,
            expanded: _isOpen(key),
            group: group,
            checked: checked,
            open: _open == key,
            visible: anyShown(pieces),
            onDelete: delete,
            onToggle: toggle,
            onTap: tap(() => _toggleBranch(key)),
            onLongPress: () => _select(key),
            onClose: () => _close(key),
          );
        case StoredSketch():
          entry = _LayerEntry(
            rank: born.indexOf(layer) + 1,
            highlighted: selectedPlan == layer.id,
            name: nameOf(layer),
            attachment: 'Ligne libre',
            mobility: layer.edges.firstOrNull?.mobilities.first.value,
            source: layer.edges.firstOrNull?.sources.first.value,
            group: group,
            checked: checked,
            open: _open == key,
            visible: !hidden.contains(layer.id),
            onDelete: delete,
            onToggle: () => _layers.toggleHidden(layer.id.value),
            onTap: tap(() => setState(() => _open = _open == key ? null : key)),
            onLongPress: () => _select(key),
            onConfront: _isTrace(layer)
                ? () {
                    setState(() => _open = null);
                    confrontGpsLayer(ref, context, _tripId, layer.id.value);
                  }
                : null,
            onClose: () => _close(key),
          );
        default:
          throw ArgumentError(layer);
      }
      // Sous un dossier ou un assemblage : il paraît et disparaît en
      // glissant, quand on l'ouvre ou le referme.
      final leaving = _folding.any((f) => key.startsWith('$f/'));
      // Il glisse dès qu'on le prend. Un dossier ou un assemblage où l'on
      // peut le lâcher s'allume quand on le survole en son milieu.
      final onto = _over == key;
      final target = AnimatedScale(
        key: _placeKey(key),
        scale: onto ? 1.15 : 1,
        duration: const Duration(milliseconds: 120),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: onto ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Draggable<_Row>(
            data: row,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            onDragStarted: () {
              setState(() => _open = null);
              _measure(rows);
            },
            onDragEnd: (_) => _hover(over: null, gap: null),
            feedback: Transform.translate(
              offset: const Offset(-15, -15),
              child: Material(
                type: MaterialType.transparency,
                child: Opacity(opacity: 0.85, child: entry),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.3, child: entry),
            child: entry,
          ),
        ),
      );
      return KeyedSubtree(
        key: ValueKey(key),
        child: row.depth == 0
            ? target
            : _Appear(leaving: leaving, child: target),
      );
    }

    /// L'espace avant la ligne [i] : fermé, il ne prend pas de place ;
    /// ouvert, il invite à y lâcher ce qu'on tient.
    Widget gapBefore(int i) {
      final open = _gapAt == i;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        width: open ? 38 : 0,
        margin: EdgeInsets.symmetric(vertical: 6, horizontal: open ? 2 : 0),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: open ? 0.12 : 0),
          borderRadius: BorderRadius.circular(10),
          border: open ? Border.all(color: scheme.primary, width: 1.5) : null,
        ),
      );
    }

    /// Où ce qu'on tient serait lâché, le doigt en [at] : au milieu d'un
    /// dossier ou d'un assemblage qui le prend, ou dans l'espace le plus
    /// proche. Mesuré sur les places des lignes au début du glisser : un
    /// espace qui s'ouvre décale les lignes à l'écran, pas la décision, et
    /// rien ne bat sous le doigt.
    void hoverAt(Offset at, _Row moved) {
      final places = _places;
      if (places.isEmpty) return;
      var gap = places.length;
      for (final (i, rect) in places.indexed) {
        if (at.dx < rect.left) {
          gap = i;
          break;
        }
        if (at.dx <= rect.right) {
          final x = (at.dx - rect.left) / rect.width;
          final row = rows[i];
          if (row.isBranch &&
              row != moved &&
              _fitsIn(moved, row.item) &&
              x > 0.25 &&
              x < 0.75) {
            _hover(over: row.key, gap: null);
            return;
          }
          gap = x < 0.5 ? i : i + 1;
          break;
        }
      }
      _hover(over: null, gap: gap);
    }

    _focus(tree);

    final bar = Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          elevation: 3,
          color: scheme.surface,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 46,
            child: Row(
              children: [
                const SizedBox(width: 14),
                if (matched)
                  _LayerEntry(
                    rank: source == null
                        ? plans.length + 1
                        : born.indexOf(source) + 1,
                    name: source == null
                        ? 'Recalage du nouveau tracé'
                        : 'Recalage de ${nameOf(source)}',
                    attachment: 'Temporaire : à fusionner dans le tracé',
                    mobility: source?.edges.firstOrNull?.mobilities.first.value,
                    source: GeometrySource.matched,
                    temporary: true,
                    open: _open == _match,
                    visible: !matchHidden,
                    onTap: () =>
                        setState(() => _open = _open == _match ? null : _match),
                    onClose: () => _close(_match),
                    onToggle: () =>
                        ref.read(matchPreviewHiddenProvider.notifier).toggle(),
                    onApply: () {
                      setState(() => _open = null);
                      ref.applyTransition(
                        pencil!.snap(sketchSectionsOf(match, camera)),
                      );
                    },
                  ),
                if (matched) const VerticalDivider(width: 9, indent: 10),
                Expanded(
                  child: rows.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(left: 22),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Aucun calque : tracez au crayon pour en créer '
                              'un.',
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                      : DragTarget<_Row>(
                          onWillAcceptWithDetails: (_) => true,
                          onMove: (d) => hoverAt(d.offset, d.data),
                          onLeave: (_) => _hover(over: null, gap: null),
                          onAcceptWithDetails: (d) {
                            final over = _over;
                            final gap = _gapAt;
                            _hover(over: null, gap: null);
                            final target = rows
                                .where((r) => r.key == over)
                                .firstOrNull;
                            if (target != null) {
                              _dropInto(d.data, target.item);
                            } else if (gap != null) {
                              dropAt(gap, d.data);
                            }
                          },
                          builder: (context, _, _) => ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 2, right: 4),
                            children: [
                              for (final (i, row) in rows.indexed) ...[
                                gapBefore(i),
                                entryOf(row, i),
                              ],
                              gapBefore(rows.length),
                            ],
                          ),
                        ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
        // Le symbole des calques, sur le bord gauche de la barre.
        Positioned(
          left: -10,
          top: 11,
          child: Tooltip(
            message: 'Calques',
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: scheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Icon(
                Icons.layers,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );

    return AnimatedOpacity(
      opacity: _moving ? 0.25 : 1,
      duration: const Duration(milliseconds: 200),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (selected != null) ...[
            _SelectionBar(
              count: selected.length,
              onDelete: () => _delete(tree, _selectedRows(tree)),
              onMerge: () => _mergeSelected(tree),
              onFile: (at) => _fileSelected(tree, at, folders, folderName),
              onAssemble: () => _assembleSelected(tree),
              onToggleHidden: () => _toggleHidden(tree, _selectedRows(tree)),
              onClose: _endSelection,
            ),
            const SizedBox(height: 8),
          ],
          bar,
        ],
      ),
    );
  }
}

/// Une ligne de la barre : un dossier, un assemblage ou un calque, à sa
/// profondeur dans l'arbre. [key] : son chemin depuis le haut, unique même
/// pour un calque montré sous deux assemblages. [parent] : le dossier ou
/// l'assemblage où il est directement, null en haut.
typedef _Row = ({Object item, int depth, String key, Object? parent});

/// Sa place dans un groupe ouvert : la profondeur du fond grisé, et s'il en
/// est le début ([opens]) ou la fin ([closes]).
typedef _Group = ({int shade, bool opens, bool closes});

extension on _Row {
  /// Un dossier ou un assemblage : il se déplie.
  bool get isBranch => item is LayerFolder || item is StoredComposition;
}

/// Une trace GPS : un calque d'une ligne, enregistré par la géolocalisation.
bool _isTrace(StoredSketch plan) =>
    plan.edges.length == 1 &&
    plan.edges.single.sources.any((s) => s.value == GeometrySource.gpsRecorded);

/// La barre des options de la sélection, au-dessus de celle des calques.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onDelete,
    required this.onMerge,
    required this.onFile,
    required this.onAssemble,
    required this.onToggleHidden,
    required this.onClose,
  });

  final int count;
  final VoidCallback onDelete;
  final VoidCallback onMerge;
  final void Function(RelativeRect at) onFile;
  final VoidCallback onAssemble;
  final VoidCallback onToggleHidden;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 3,
      color: theme.colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            const Spacer(),
            IconButton(
              tooltip: 'Supprimer (dossiers et assemblages avec leurs calques)',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
            // Fusionner, ranger, assembler : à partir de deux.
            if (count >= 2) ...[
              IconButton(
                tooltip: 'Fusionner en un seul calque',
                icon: const Icon(Icons.merge),
                onPressed: onMerge,
              ),
              Builder(
                builder: (button) => IconButton(
                  tooltip: 'Ranger dans un dossier',
                  icon: const Icon(Icons.drive_file_move_outlined),
                  onPressed: () => onFile(_placeOf(button)),
                ),
              ),
              IconButton(
                tooltip: 'Assembler, sans les modifier',
                icon: const Icon(Icons.link),
                onPressed: onAssemble,
              ),
            ],
            IconButton(
              tooltip: 'Masquer ou montrer',
              icon: const Icon(Icons.visibility_outlined),
              onPressed: onToggleHidden,
            ),
            IconButton(
              tooltip: 'Fermer la sélection',
              icon: const Icon(Icons.close),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// Un calque de la barre : son icône et, ouverte, sa fiche au-dessus.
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
    this.onDisassemble,
    this.checked,
    this.highlighted = false,
    this.onConfront,
    this.folder = false,
    this.expanded = false,
    this.onRename,
    required this.open,
    required this.visible,
    required this.onTap,
    this.onLongPress,
    required this.onClose,
    this.onToggle,
    this.onDelete,
    this.onApply,
    this.group,
  });

  final int rank;
  final String name;
  final String attachment;
  final MobilityType? mobility;

  /// Comment sa ligne a été faite : à la main, recalée, calculée, au GPS.
  final GeometrySource? source;

  /// Un calque qui n'existe pas encore : le recalage proposé du tracé.
  final bool temporary;

  /// Un assemblage de plusieurs calques.
  final bool composite;

  /// L'itinéraire suivi du voyage.
  final bool followed;

  /// Le suivre, ou ne plus le suivre.
  final VoidCallback? onFollow;

  /// Défaire l'assemblage, sans toucher à ses calques.
  final VoidCallback? onDisassemble;

  /// En sélection : pris ou non. Null hors sélection.
  final bool? checked;

  /// Désigné sur la carte, ou redessiné au crayon.
  final bool highlighted;

  /// Confronte cette trace GPS à l'itinéraire suivi.
  final VoidCallback? onConfront;

  /// Un dossier de calques, et s'il est déplié.
  final bool folder;
  final bool expanded;

  /// Nomme le dossier.
  final VoidCallback? onRename;

  final bool open;
  final bool visible;
  final VoidCallback onTap;

  /// Le sélectionne.
  final VoidCallback? onLongPress;

  /// La fiche perd la main : touche ailleurs, souris qui s'en va.
  final VoidCallback onClose;

  /// Le masque ou le montre.
  final VoidCallback? onToggle;

  /// Le supprime (un dossier ou un assemblage, avec ses calques).
  final VoidCallback? onDelete;

  /// Sa place dans un groupe ouvert ; null hors de tout groupe.
  final _Group? group;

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
    final scheme = Theme.of(context).colorScheme;
    final color = widget.mobility == null
        ? scheme.onSurfaceVariant
        : MobilityAppearances.of(widget.mobility).color;
    final group = widget.group;

    return TapRegion(
      groupId: _group,
      onTapOutside: (_) => widget.onClose(),
      // La fiche va dans l'overlay de l'écran, pas dans celui de la liste
      // rangeable, qui n'a que la hauteur de la barre. Elle se pose
      // au-dessus de l'icône, centrée sur elle autant que l'écran le permet.
      child: OverlayPortal.overlayChildLayoutBuilder(
        overlayLocation: OverlayChildLocation.rootOverlay,
        controller: _portal,
        overlayChildBuilder: (_, info) {
          if (!widget.open) return const SizedBox.shrink();
          final icon = MatrixUtils.transformRect(
            info.childPaintTransform,
            Offset.zero & info.childSize,
          );
          final width = info.overlaySize.width;
          return Stack(
            children: [
              Positioned(
                left: 8,
                right: 8,
                bottom: info.overlaySize.height - icon.top + 12,
                child: Align(
                  alignment: Alignment(
                    (icon.center.dx / width * 2 - 1).clamp(-1.0, 1.0),
                    1,
                  ),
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
                        onConfront: widget.onConfront,
                        onFollow: widget.onFollow,
                        followed: widget.followed,
                        onDisassemble: widget.onDisassemble,
                        onRename: widget.onRename,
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
              onLongPress: widget.onLongPress,
              radius: 18,
              child: Container(
                padding: EdgeInsets.only(
                  left: group?.opens ?? false ? 5 : 3,
                  right: group?.closes ?? false ? 5 : 3,
                ),
                margin: const EdgeInsets.symmetric(vertical: 4),
                // Dans un dossier ou un assemblage ouvert : son fond grisé
                // montre ce qui est dedans, et ce qui est dehors.
                decoration: group == null || group.shade == 0
                    ? null
                    : BoxDecoration(
                        color: scheme.onSurface.withValues(
                          alpha: 0.07 * group.shade,
                        ),
                        borderRadius: BorderRadius.horizontal(
                          left: group.opens
                              ? const Radius.circular(12)
                              : Radius.zero,
                          right: group.closes
                              ? const Radius.circular(12)
                              : Radius.zero,
                        ),
                      ),
                child: Center(
                  child: _LayerIcon(
                    rank: widget.rank,
                    color: widget.visible
                        ? color
                        : color.withValues(alpha: 0.3),
                    selected: widget.open || widget.checked == true,
                    highlighted: widget.highlighted,
                    mobility: widget.mobility,
                    source: widget.source,
                    temporary: widget.temporary,
                    composite: widget.composite,
                    folder: widget.folder,
                    expanded: widget.expanded,
                    followed: widget.followed,
                    checked: widget.checked,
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
    this.checked,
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

  /// En sélection : coché ou non, une case en bas à droite à la place de
  /// la pastille. Null hors sélection.
  final bool? checked;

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
        clipBehavior: Clip.none,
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
                  // Comment il a été tracé ; à défaut, sa mobilité.
                  : _sourceIcon(source) ??
                        (_mobilityIcon(mobility) ?? Icons.layers_outlined),
              size: 20,
              color: temporary ? color.withValues(alpha: 0.45) : color,
            ),
          ),
          if (checked case final on?)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Icon(
                  on ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 14,
                  color: on ? scheme.primary : scheme.outline,
                ),
              ),
            )
          // Sa mobilité en pastille, sous la façon dont il a été tracé.
          else if (_mobilityIcon(mobility) case final icon?
              when !composite && _sourceIcon(source) != null)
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

/// La façon dont une ligne a été tracée : l'icône du calque.
IconData? _sourceIcon(GeometrySource? source) => switch (source) {
  GeometrySource.drawn => Icons.gesture,
  GeometrySource.lined => Icons.polyline,
  GeometrySource.matched => Icons.alt_route,
  GeometrySource.computed => Icons.directions,
  GeometrySource.gpsRecorded => Icons.gps_fixed,
  null => null,
};

/// La mobilité d'un calque, en pastille ; null si elle n'est pas déclarée.
IconData? _mobilityIcon(MobilityType? mobility) =>
    mobility == null || mobility == MobilityType.unknown
    ? null
    : mobility.display.icon;

/// La fiche d'un calque, ouverte au-dessus de la barre : son nom, et ce qui
/// n'appartient qu'à lui. Ce qui vaut pour plusieurs calques à la fois est
/// dans la barre de sélection.
class _LayerCard extends StatelessWidget {
  const _LayerCard({
    required this.name,
    required this.attachment,
    required this.visible,
    this.onToggle,
    this.onApply,
    this.onConfront,
    this.onFollow,
    this.followed = false,
    this.onDisassemble,
    this.onRename,
    this.onDelete,
  });

  final String name;
  final String attachment;
  final bool visible;
  final VoidCallback? onToggle;
  final VoidCallback? onApply;
  final VoidCallback? onConfront;
  final VoidCallback? onFollow;
  final bool followed;
  final VoidCallback? onDisassemble;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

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
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.labelLarge),
                  Text(attachment, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 4),
            if (onRename != null)
              IconButton(
                tooltip: 'Nommer',
                icon: const Icon(Icons.edit_outlined),
                onPressed: onRename,
              ),
            if (onFollow != null)
              IconButton(
                tooltip: followed
                    ? 'Ne plus suivre cet itinéraire'
                    : 'Suivre cet itinéraire',
                icon: Icon(followed ? Icons.flag : Icons.outlined_flag),
                onPressed: onFollow,
              ),
            if (onDisassemble != null)
              IconButton(
                tooltip: 'Désassembler (les calques restent)',
                icon: const Icon(Icons.link_off),
                onPressed: onDisassemble,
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

/// Un calque sous un dossier ou un assemblage qu'on ouvre : il paraît en
/// s'élargissant ; quand on le referme ([leaving]), il disparaît de même.
class _Appear extends StatefulWidget {
  const _Appear({required this.leaving, required this.child});

  static const duration = Duration(milliseconds: 220);

  final bool leaving;
  final Widget child;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _Appear.duration,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.leaving) _controller.forward();
  }

  @override
  void didUpdateWidget(_Appear old) {
    super.didUpdateWidget(old);
    if (widget.leaving != old.leaving) {
      widget.leaving ? _controller.reverse() : _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
    sizeFactor: _curve,
    axis: Axis.horizontal,
    alignment: Alignment.centerLeft,
    child: FadeTransition(opacity: _curve, child: widget.child),
  );
}
