import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/app_services/app_services.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_block_editors.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_image_viewer.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/domain_features/stored_file/injection/injection.dart';
import 'package:vamos_cartographie/ui_kit/inputs/options_menu_button.dart';
import 'package:vamos_cartographie/ui_kit/views/paper_lines.dart';

/// Le contenu d'un objet du voyage, à composer : notes et photos dans **une
/// seule** rangée réordonnable.
///
/// On saisit la poignée d'un bloc et on le glisse tout de suite, sans appui
/// long. L'ordre porte le reste : la première photo sert de couverture, la
/// première note de description. Toucher un bloc l'ouvre pour l'écrire ou le
/// retirer ; le bouton de tête ajoute, et demande d'abord quoi. Le « i » dit
/// tout cela, plutôt qu'un paragraphe sous la rangée.
///
/// Même mécanique que le sélecteur de photos (`ReorderableListView`,
/// `ReorderableDragStartListener`, poignée seule), dont il reprend les
/// réglages pour que les deux se manipulent pareil.
class ContentCarouselPicker extends ConsumerStatefulWidget {
  const ContentCarouselPicker({super.key, required this.container});

  final ContentContainer container;

  @override
  ConsumerState<ContentCarouselPicker> createState() =>
      _ContentCarouselPickerState();
}

class _ContentCarouselPickerState extends ConsumerState<ContentCarouselPicker>
    with _ContentComposer<ContentCarouselPicker> {
  static const double _tile = 80;
  static const double _gap = 8;

  @override
  ContentContainer get container => widget.container;

  @override
  Widget build(BuildContext context) {
    final blocks = watchBlocks();
    final firstImage = coverOf(blocks)?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _tile,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            // Seule la poignée saisit : le reste du bloc garde le défilement
            // de la fiche et le toucher.
            buildDefaultDragHandles: false,
            itemCount: blocks.length,
            header: Padding(
              padding: const EdgeInsets.only(right: _gap),
              child: _AddMenu(
                size: _tile,
                busy: _uploading,
                onAddImages: _addImages,
                onAddNote: _addNote,
              ),
            ),
            onReorderStart: (_) => HapticFeedback.selectionClick(),
            onReorderItem: (from, to) => _reorder(blocks, from, to),
            proxyDecorator: _lifted,
            itemBuilder: (context, i) {
              final block = blocks[i];
              return Padding(
                // La clé identifie le bloc déplacé : elle va sur le widget que
                // rend itemBuilder, donc sur le Padding.
                key: ValueKey(block.id),
                padding: const EdgeInsets.only(right: _gap),
                child: _Tile(
                  block: block,
                  size: _tile,
                  isCover: block.id == firstImage,
                  onTap: () => editContentBlock(
                    context,
                    ref,
                    container: widget.container,
                    block: block,
                  ),
                  dragHandle: blocks.length > 1
                      ? ReorderableDragStartListener(
                          index: i,
                          child: const _DragHandle(),
                        )
                      : null,
                ),
              );
            },
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Comment composer le contenu',
              visualDensity: VisualDensity.compact,
              onPressed: () => _explainComposition(
                context,
                gestures:
                    'Glissez la poignée d’un bloc pour le déplacer. Touchez '
                    'un bloc pour l’écrire ou le retirer.',
              ),
            ),
            const Spacer(),
            if (blocks.isNotEmpty)
              ContentPreviewButton(container: widget.container),
          ],
        ),
      ],
    );
  }

  /// Le bloc saisi se soulève : plus grand, avec une ombre.
  static Widget _lifted(Widget child, int index, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final t = Curves.easeOut.transform(animation.value);
          return Transform.scale(
            scale: 1 + 0.1 * t,
            child: Material(
              elevation: 8 * t,
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: child,
            ),
          );
        },
      );
}

/// Le contenu d'un objet du voyage, à composer en grand (le carnet du
/// voyage) : les blocs en grille, lignes et colonnes, qui défile vers le bas.
/// Le bouton d'ajout ouvre la grille, l'aperçu est en bas, au centre et mis
/// en avant.
///
/// Les gestes, sans poignée :
/// - appuyer sur un bloc et le glisser, tout de suite, le pose sur la case où
///   il doit aller ;
/// - le maintenir sans bouger le sélectionne, dès que l'appui long est
///   reconnu : une case à cocher sur chaque bloc, et en bas de quoi retirer
///   la sélection ou l'annuler. Plus rien de coché, la sélection s'en va ;
/// - toucher une note l'ouvre pour l'écrire, une photo pour la voir en
///   grand et la retoucher.
class ContentGridPicker extends ConsumerStatefulWidget {
  const ContentGridPicker({super.key, required this.container});

  final ContentContainer container;

  @override
  ConsumerState<ContentGridPicker> createState() => _ContentGridPickerState();
}

class _ContentGridPickerState extends ConsumerState<ContentGridPicker>
    with _ContentComposer<ContentGridPicker> {
  static const double _gap = 10;

  /// La plus petite case : en dessous, une colonne de moins.
  static const double _minTile = 100;

  /// L'ordre montré pendant qu'on glisse un bloc : le bloc soulevé y est
  /// déjà à la place où il tomberait, et les autres s'écartent pour la lui
  /// faire. Null hors glissement.
  List<ContentBlock>? _preview;

  /// Le bloc soulevé.
  ContentBlockId? _moving;

  /// La grille (pour situer le doigt) et son défilement (pour la faire
  /// défiler quand le bloc soulevé approche d'un bord).
  final _gridKey = GlobalKey();
  final _scroll = ScrollController();

  /// Les cases se poussent en douceur.
  static const _shift = Duration(milliseconds: 180);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Les blocs cochés. Tant qu'il y en a, on est en sélection : les cases à
  /// cocher sont là, et la barre du bas propose de retirer ou d'annuler.
  final Set<ContentBlockId> _selected = {};

  bool get _selecting => _selected.isNotEmpty;

  @override
  ContentContainer get container => widget.container;

  void _toggle(ContentBlockId id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _cancelSelection() => setState(_selected.clear);

  void _open(ContentBlock block) => switch (block) {
    final ImageBlock image => showContentImage(
      context,
      container: container,
      block: image,
    ),
    NoteBlock() => editContentBlock(
      context,
      ref,
      container: container,
      block: block,
    ),
  };

  Future<void> _removeSelected() async {
    final count = _selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          count > 1 ? 'Retirer ces $count contenus ?' : 'Retirer ce contenu ?',
        ),
        content: const Text('Les notes et photos retirées seront perdues.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ids = [..._selected];
    _cancelSelection();
    for (final id in ids) {
      await removeContentBlock(ref, container, id);
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocks = watchBlocks();
    final firstImage = coverOf(blocks)?.id;
    // Un bloc retiré ailleurs ne reste pas sélectionné.
    _selected.removeWhere((id) => !blocks.any((b) => b.id == id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = max(
                3,
                ((constraints.maxWidth + _gap) / (_minTile + _gap)).floor(),
              );
              final tile =
                  (constraints.maxWidth - _gap * (columns - 1)) / columns;
              return _grid(
                blocks,
                columns: columns,
                tile: tile,
                viewport: constraints.maxHeight,
                firstImage: firstImage,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _selecting ? _selectionBar() : _previewBar(blocks),
      ],
    );
  }

  Widget _previewBar(List<ContentBlock> blocks) => Row(
    children: [
      IconButton(
        icon: const Icon(Icons.info_outline),
        tooltip: 'Comment composer le contenu',
        onPressed: () => _explainComposition(
          context,
          gestures:
              'Appuyez sur un bloc et glissez-le : les autres s’écartent '
              'pour lui faire place. Maintenez-le sans bouger pour en '
              'sélectionner plusieurs. '
              'Touchez une note pour l’écrire, une photo pour la voir en '
              'grand et la retoucher.',
        ),
      ),
      Expanded(
        child: Center(
          child: FilledButton.icon(
            onPressed: blocks.isEmpty
                ? null
                : () => showContentStory(context, container: container),
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('Aperçu'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(200, 52),
              textStyle: Theme.of(context).textTheme.titleMedium,
              elevation: 3,
            ),
          ),
        ),
      ),
      // Le pendant du « i » : l'aperçu reste au centre.
      const SizedBox(width: 48),
    ],
  );

  Widget _selectionBar() {
    final scheme = Theme.of(context).colorScheme;
    final count = _selected.length;
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            TextButton(
              onPressed: _cancelSelection,
              child: const Text('Annuler'),
            ),
            Expanded(
              child: Text(
                '$count choisi${count > 1 ? 's' : ''}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            FilledButton.icon(
              onPressed: _removeSelected,
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer'),
            ),
          ],
        ),
      ),
    );
  }

  /// La case [slot] de la grille, la première étant celle de l'ajout.
  Offset _slotOffset(int slot, int columns, double tile) => Offset(
    (slot % columns) * (tile + _gap),
    (slot ~/ columns) * (tile + _gap),
  );

  /// Les blocs posés à leur case, qui glissent vers la nouvelle quand
  /// l'ordre montré change. Toute la grille reçoit le bloc soulevé : c'est
  /// la position du doigt, pas la case survolée, qui dit où il tombera.
  Widget _grid(
    List<ContentBlock> blocks, {
    required int columns,
    required double tile,
    required double viewport,
    required ContentBlockId? firstImage,
  }) {
    final shown = _preview ?? blocks;
    final rows = (shown.length + 1 + columns - 1) ~/ columns;
    final height = rows * tile + (rows - 1) * _gap;

    return DragTarget<ContentBlockId>(
      onMove: (details) => _hover(
        details.offset,
        columns: columns,
        tile: tile,
        viewport: viewport,
      ),
      onAcceptWithDetails: (details) => _drop(blocks, details.data),
      builder: (context, _, _) => SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.only(bottom: 16),
        child: SizedBox(
          key: _gridKey,
          height: height,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: tile,
                height: tile,
                child: _AddMenu(
                  size: tile,
                  busy: _uploading,
                  onAddImages: _addImages,
                  onAddNote: _addNote,
                ),
              ),
              for (final (i, block) in shown.indexed)
                AnimatedPositioned(
                  // La clé suit le bloc : il glisse d'une case à l'autre au
                  // lieu d'être redessiné ailleurs.
                  key: ValueKey(block.id),
                  duration: _shift,
                  curve: Curves.easeOut,
                  left: _slotOffset(i + 1, columns, tile).dx,
                  top: _slotOffset(i + 1, columns, tile).dy,
                  width: tile,
                  height: tile,
                  child: _cell(blocks, block, tile, firstImage),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Le bloc soulevé survole la grille, son coin en [feedback] : il prend la
  /// case sous son centre, et les autres s'écartent.
  void _hover(
    Offset feedback, {
    required int columns,
    required double tile,
    required double viewport,
  }) {
    final preview = _preview;
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (preview == null || box == null) return;

    final center = box.globalToLocal(feedback) + Offset(tile, tile) * 0.54;
    final column = (center.dx / (tile + _gap)).floor().clamp(0, columns - 1);
    final row = max(0, (center.dy / (tile + _gap)).floor());
    // La case de l'ajout reste la première : on tombe au plus tôt juste
    // après elle.
    final index = (row * columns + column - 1).clamp(0, preview.length - 1);
    final from = preview.indexWhere((b) => b.id == _moving);
    if (from >= 0 && from != index) {
      setState(() {
        final next = [...preview];
        next.insert(index, next.removeAt(from));
        _preview = next;
      });
    }

    // Près d'un bord de la vue, la grille défile sous le bloc soulevé.
    if (!_scroll.hasClients) return;
    final inView = center.dy - _scroll.offset;
    const edge = 48.0;
    final step = inView < edge
        ? -12.0
        : inView > viewport - edge
        ? 12.0
        : 0.0;
    if (step != 0) {
      _scroll.jumpTo(
        (_scroll.offset + step).clamp(0, _scroll.position.maxScrollExtent),
      );
    }
  }

  /// Le bloc soulevé est lâché sur la grille : l'ordre montré devient
  /// l'ordre enregistré.
  void _drop(List<ContentBlock> blocks, ContentBlockId id) {
    final preview = _preview;
    if (preview == null) return;
    final from = blocks.indexWhere((b) => b.id == id);
    final to = preview.indexWhere((b) => b.id == id);
    if (from >= 0 && to >= 0 && from != to) _reorder(blocks, from, to);
  }

  /// La case d'un bloc : on l'y soulève tout de suite, ou on la coche par un
  /// appui long.
  Widget _cell(
    List<ContentBlock> blocks,
    ContentBlock block,
    double tile,
    ContentBlockId? firstImage,
  ) {
    final selected = _selected.contains(block.id);
    Widget tileOf({VoidCallback? onTap}) => _Tile(
      block: block,
      size: tile,
      isCover: block.id == firstImage,
      onTap: onTap ?? () {},
    );

    // Glisser dès l'appui : le bloc part dès que le doigt bouge. S'il ne
    // bouge pas, l'appui long le sélectionne, sans attendre qu'on lâche.
    return Draggable<ContentBlockId>(
      data: block.id,
      // Sa case reste, vide, à la place où il tombera : le Draggable, lui,
      // doit rester monté jusqu'au bout du geste.
      childWhenDragging: const _DropGap(),
      feedback: SizedBox.square(
        dimension: tile * 1.08,
        child: Material(
          elevation: 10,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: tileOf(),
        ),
      ),
      onDragStarted: () {
        HapticFeedback.selectionClick();
        setState(() {
          _moving = block.id;
          _preview = [...blocks];
        });
      },
      // Lâché ailleurs que sur la grille : chacun revient à sa place.
      onDragEnd: (_) => setState(() {
        _moving = null;
        _preview = null;
      }),
      child: GestureDetector(
        onLongPress: () {
          HapticFeedback.mediumImpact();
          _toggle(block.id);
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 3,
                  )
                : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              tileOf(
                onTap: _selecting
                    ? () => _toggle(block.id)
                    : () => _open(block),
              ),
              if (_selecting)
                Positioned(
                  top: 4,
                  left: 4,
                  child: _SelectBox(
                    selected: selected,
                    onTap: () => _toggle(block.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La place où tombera le bloc soulevé : une case vide, en pointillé
/// discret.
class _DropGap extends StatelessWidget {
  const _DropGap();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
        width: 2,
      ),
    ),
  );
}

/// La case à cocher d'un bloc, en sélection : ronde, lisible sur une photo
/// comme sur une note.
class _SelectBox extends StatelessWidget {
  const _SelectBox({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? scheme.primary
              : Colors.white.withValues(alpha: 0.85),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline,
            width: 2,
          ),
        ),
        child: selected
            ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
            : null,
      ),
    );
  }
}

/// Ce que disait le paragraphe sous la rangée : au « i » de le donner, à
/// qui le demande.
Future<void> _explainComposition(
  BuildContext context, {
  required String gestures,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    icon: const Icon(Icons.info_outline),
    content: Text(
      'Ajoutez des photos et des notes : leur ordre est celui que verront '
      'vos lecteurs. La première photo sert de couverture, la première note '
      'de description.\n\n$gestures',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Compris'),
      ),
    ],
  ),
);

/// Ce que partagent la rangée et la grille : la liste des blocs, dans l'ordre
/// local le temps d'un déplacement, et de quoi ajouter, réordonner.
mixin _ContentComposer<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  ContentContainer get container;

  /// L'ordre montré depuis le relâcher jusqu'à la réponse du serveur : sans
  /// lui la rangée reviendrait à l'ancien ordre le temps du rechargement.
  List<ContentBlock>? _dragged;

  /// Un envoi de photo est en cours : le bouton se fait patienter.
  bool _uploading = false;

  /// Les blocs à montrer. À appeler dans `build`.
  List<ContentBlock> watchBlocks() {
    final blocksAsync = ref.watch(contentBlocksProvider(container));

    ref.listen(contentBlocksProvider(container), (_, next) {
      // Le serveur a répondu : son ordre fait foi, l'ordre local s'effface.
      if (next.isLoading || !next.hasValue || _dragged == null) return;
      setState(() => _dragged = null);
    });

    return _dragged ?? blocksAsync.value ?? const <ContentBlock>[];
  }

  /// Déplace le bloc de [from] à [to], index d'arrivée une fois le bloc
  /// retiré : c'est ce que donne déjà `onReorderItem`, qui ne nous appelle
  /// pas quand la position ne change pas.
  void _reorder(List<ContentBlock> blocks, int from, int to) {
    final next = [...blocks];
    next.insert(to, next.removeAt(from));
    setState(() => _dragged = next);
    reorderContent(
      ref,
      container,
      blockIds: [for (final block in next) block.id],
    );
  }

  Future<void> _addNote() async {
    final note = await askContentNote(context);
    if (note == null || !mounted) return;
    await addContentNote(ref, container, title: note.title, text: note.text);
  }

  Future<void> _addImages() async {
    final files = await pickImages();
    if (files.isEmpty || !mounted) return;

    setState(() => _uploading = true);
    final uploader = ref.read(storedFileStoreProvider.notifier);
    for (final file in files) {
      // L'envoi rend un fichier que rien ne possède : c'est le bloc qui le
      // porte ensuite, et son rang.
      final uploaded = await uploader.uploadUnattached(file);
      if (!mounted) return;
      // Les deux branches rendent un Future<void> : fold exige un même type
      // des deux côtés.
      await uploaded.fold((_) async {}, (fileId) async {
        await addContentImage(ref, container, fileId: fileId);
      });
      if (!mounted) return;
    }
    setState(() => _uploading = false);
  }
}

/// Un bloc dans la rangée : la photo, ou la note en vignette de texte.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.block,
    required this.size,
    required this.isCover,
    required this.onTap,
    this.dragHandle,
  });

  final ContentBlock block;
  final double size;
  final bool isCover;
  final VoidCallback onTap;
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              // Le motif lie la valeur narrowée : `block` est un champ public,
              // que Dart ne promeut pas.
              child: switch (block) {
                ImageBlock(:final url) => Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, _, _) =>
                      ColoredBox(color: scheme.surfaceContainerHighest),
                ),
                final NoteBlock note => _NotePreview(note: note),
              },
            ),
            // L'étoile dit laquelle des photos sert de couverture.
            if (isCover)
              const Positioned(
                top: 2,
                right: 2,
                child: Icon(Icons.star, size: 16, color: Colors.white),
              ),
            if (dragHandle != null)
              Align(alignment: Alignment.bottomLeft, child: dragHandle),
          ],
        ),
      ),
    );
  }
}

class _NotePreview extends StatelessWidget {
  const _NotePreview({required this.note});

  final NoteBlock note;

  /// Les lignes de la page, en vignette : assez serrées pour qu'on en voie
  /// plusieurs, assez espacées pour qu'on les distingue.
  static const _lineHeight = 10.0;
  static const _margin = 9.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = note.title.trim();
    final text = note.text.trim();
    return ColoredBox(
      // Le papier, comme la page qui s'ouvre quand on touche la vignette.
      color: theme.colorScheme.surfaceContainerLowest,
      child: PaperLines(
        lineHeight: _lineHeight,
        margin: _margin,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_margin + 3, 4, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty)
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Expanded(
                child: Text(
                  text.isEmpty ? 'Page blanche' : text,
                  maxLines: title.isEmpty ? 5 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le seul bouton d'ajout, en tête de la rangée : touché, il demande quoi
/// ajouter — une photo ou une note. Deux boutons côte à côte posaient la
/// question avant qu'on l'ait, et prenaient la place de deux blocs.
class _AddMenu extends StatelessWidget {
  const _AddMenu({
    required this.size,
    required this.busy,
    required this.onAddImages,
    required this.onAddNote,
  });

  final double size;

  /// Un envoi de photo est en cours : le bouton se fait patienter.
  final bool busy;

  final VoidCallback onAddImages;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<void>(
      tooltip: 'Ajouter',
      enabled: !busy,
      padding: EdgeInsets.zero,
      // Sous le bouton, pour le laisser voir.
      offset: Offset(0, size + 8),
      clipBehavior: Clip.antiAlias,
      shape: optionsMenuShape,
      popUpAnimationStyle: optionsMenuAnimation,
      itemBuilder: (_) => [
        optionsMenuItem(
          icon: Icons.add_photo_alternate_outlined,
          label: 'Photo',
          onTap: onAddImages,
        ),
        optionsMenuItem(
          icon: Icons.note_add_outlined,
          label: 'Note',
          onTap: onAddNote,
        ),
      ],
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.add, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// La prise d'un bloc : une zone de 40 px, plus facile à saisir que l'icône.
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) => const MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: SizedBox(
      width: 40,
      height: 40,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: EdgeInsets.all(4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            child: Padding(
              padding: EdgeInsets.all(3),
              child: Icon(Icons.drag_indicator, color: Colors.white, size: 16),
            ),
          ),
        ),
      ),
    ),
  );
}
