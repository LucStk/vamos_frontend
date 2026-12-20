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
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/ui_kit/views/paper_lines.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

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
              tooltip: context.l10n.contentHelpTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: () => _explainComposition(
                context,
                gestures: context.l10n.contentHelpGesturesList,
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

/// Le contenu d'un objet du voyage en carnet (celui du voyage) : ses blocs
/// les uns sous les autres, les photos en pleine largeur, les notes en page.
/// Un sliver, à poser dans le défilement de la feuille qui le porte.
///
/// Le lecteur ne fait que lire. L'éditeur voit la même page, et de quoi la
/// composer :
/// - une barre « + » avant le premier bloc, entre deux blocs et après le
///   dernier : touchée, elle demande quoi ajouter à cet endroit ;
/// - un bloc se déplace par sa poignée, tout de suite, ou par un appui long
///   n'importe où sur lui ;
/// - toucher une note l'ouvre pour l'écrire, une photo pour la voir en
///   grand et la retoucher.
class ContentNotebook extends ConsumerStatefulWidget {
  const ContentNotebook({
    super.key,
    required this.container,
    required this.editable,
    required this.emptyHint,
  });

  final ContentContainer container;
  final bool editable;

  /// Dit au lecteur qu'il n'y a rien à lire.
  final String emptyHint;

  @override
  ConsumerState<ContentNotebook> createState() => _ContentNotebookState();
}

class _ContentNotebookState extends ConsumerState<ContentNotebook>
    with _ContentComposer<ContentNotebook> {
  static const double _gap = 20;

  @override
  ContentContainer get container => widget.container;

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

  @override
  Widget build(BuildContext context) {
    final blocks = watchBlocks();
    return widget.editable ? _composer(blocks) : _reader(blocks);
  }

  Widget _reader(List<ContentBlock> all) {
    final loaded = ref.watch(contentBlocksProvider(container)).hasValue;
    // Une note vide n'a rien à dire au lecteur.
    final blocks = [
      for (final b in all)
        if (b is! NoteBlock || !b.isEmpty) b,
    ];
    if (!loaded) return const SliverToBoxAdapter();
    if (blocks.isEmpty) {
      return SliverToBoxAdapter(child: _NotebookHint(widget.emptyHint));
    }
    return SliverList.separated(
      itemCount: blocks.length,
      separatorBuilder: (_, _) => const SizedBox(height: _gap),
      itemBuilder: (context, i) => _NotebookBlock(block: blocks[i]),
    );
  }

  Widget _composer(List<ContentBlock> blocks) {
    Widget insertBar(int at) => _InsertBar(
      busy: _uploading && _uploadingAt == at,
      enabled: !_uploading,
      onAddImages: () => _addImages(at: at),
      onAddNote: () => _addNote(at: at),
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: insertBar(0)),
        if (blocks.isEmpty)
          SliverToBoxAdapter(
            child: _NotebookHint(context.l10n.contentHelpIntro),
          ),
        SliverReorderableList(
          itemCount: blocks.length,
          onReorderStart: (_) => HapticFeedback.selectionClick(),
          onReorderItem: (from, to) => _reorder(blocks, from, to),
          proxyDecorator: _lifted,
          // Chaque bloc emporte la barre qui le suit : entre deux blocs, il
          // en reste toujours une.
          itemBuilder: (context, i) {
            final block = blocks[i];
            return ReorderableDelayedDragStartListener(
              key: ValueKey(block.id),
              index: i,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _open(block),
                          child: _NotebookBlock(block: block, editable: true),
                        ),
                      ),
                      if (blocks.length > 1)
                        ReorderableDragStartListener(
                          index: i,
                          child: const _NotebookDragHandle(),
                        ),
                    ],
                  ),
                  insertBar(i + 1),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Le bloc saisi se soulève de la page, avec une ombre.
  static Widget _lifted(Widget child, int index, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final t = Curves.easeOut.transform(animation.value);
          return Material(
            elevation: 8 * t,
            color: _NotebookBlock.paper.withValues(alpha: t),
            borderRadius: BorderRadius.circular(8),
            child: child,
          );
        },
      );
}

/// Un bloc dans le carnet : la photo collée en pleine largeur, sa légende
/// dessous ; ou la note, son titre puis son texte.
class _NotebookBlock extends StatelessWidget {
  const _NotebookBlock({required this.block, this.editable = false});

  /// Le papier du carnet, sous un bloc soulevé.
  static const paper = Color(0xFFF6F2E8);

  final ContentBlock block;

  /// L'éditeur voit aussi les notes vides, pour pouvoir les ouvrir.
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return switch (block) {
      final ImageBlock image => _image(theme, image),
      final NoteBlock note => _note(context, theme, note),
    };
  }

  /// Une photo à bord blanc, un peu soulevée de la page.
  Widget _image(ThemeData theme, ImageBlock image) {
    final caption = image.caption.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Image.network(
                image.url,
                fit: BoxFit.fitWidth,
                // Tant qu'elle n'est pas là, la photo réserve une place à
                // peu près la sienne : la page ne saute pas autant.
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync
                    ? AspectRatio(
                        aspectRatio: 4 / 3,
                        child: ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      )
                    : child,
                errorBuilder: (context, _, _) => AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _note(BuildContext context, ThemeData theme, NoteBlock note) {
    final title = note.title.trim();
    final text = note.text.trim();
    if (title.isEmpty && text.isEmpty) {
      return Text(
        context.l10n.contentBlankPage,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontStyle: FontStyle.italic,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Le titre est facultatif : beaucoup de notes n'en ont pas.
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (text.isNotEmpty) Text(text, style: theme.textTheme.prose),
      ],
    );
  }
}

class _NotebookHint extends StatelessWidget {
  const _NotebookHint(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

/// La barre « + » entre deux blocs du carnet : touchée, elle demande quoi
/// ajouter à cet endroit — une photo ou une note.
class _InsertBar extends StatelessWidget {
  const _InsertBar({
    required this.busy,
    required this.enabled,
    required this.onAddImages,
    required this.onAddNote,
  });

  /// L'envoi en cours arrive ici : la barre se fait patienter.
  final bool busy;

  /// Un envoi est en cours ailleurs : on attend qu'il ait fini.
  final bool enabled;

  final VoidCallback onAddImages;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final line = Expanded(
      child: Container(height: 1, color: scheme.outlineVariant),
    );
    return PopupMenuButton<void>(
      tooltip: context.l10n.commonAdd,
      enabled: enabled,
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      clipBehavior: Clip.antiAlias,
      shape: optionsMenuShape,
      popUpAnimationStyle: optionsMenuAnimation,
      itemBuilder: (_) => [
        optionsMenuItem(
          icon: Icons.add_photo_alternate_outlined,
          label: context.l10n.contentPhoto,
          onTap: onAddImages,
        ),
        optionsMenuItem(
          icon: Icons.note_add_outlined,
          label: context.l10n.contentNote,
          onTap: onAddNote,
        ),
      ],
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            line,
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outline),
              ),
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(5),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.add, size: 18, color: scheme.onSurfaceVariant),
            ),
            line,
          ],
        ),
      ),
    );
  }
}

/// La poignée d'un bloc du carnet, à sa droite : on le déplace tout de suite.
class _NotebookDragHandle extends StatelessWidget {
  const _NotebookDragHandle();

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: SizedBox(
      width: 40,
      height: 40,
      child: Icon(
        Icons.drag_indicator,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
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
      '${context.l10n.contentHelpIntro}\n\n$gestures',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.commonGotIt),
      ),
    ],
  ),
);

/// Ce que partagent la rangée et le carnet : la liste des blocs, dans l'ordre
/// local le temps d'un déplacement, et de quoi ajouter, réordonner.
mixin _ContentComposer<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  ContentContainer get container;

  /// L'ordre montré depuis le relâcher jusqu'à la réponse du serveur : sans
  /// lui la rangée reviendrait à l'ancien ordre le temps du rechargement.
  List<ContentBlock>? _dragged;

  /// Un envoi de photo est en cours : le bouton se fait patienter.
  bool _uploading = false;

  /// La place demandée pour les photos en cours d'envoi. Null : à la fin.
  int? _uploadingAt;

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

  /// [at] : la place de la note. Null : à la fin.
  Future<void> _addNote({int? at}) async {
    final note = await askContentNote(context);
    if (note == null || !mounted) return;
    await addContentNote(
      ref,
      container,
      title: note.title,
      text: note.text,
      at: at,
    );
  }

  /// [at] : la place de la première photo, les suivantes après elle. Null :
  /// à la fin.
  Future<void> _addImages({int? at}) async {
    final files = await pickImages();
    if (files.isEmpty || !mounted) return;

    setState(() {
      _uploading = true;
      _uploadingAt = at;
    });
    final uploader = ref.read(storedFileStoreProvider.notifier);
    for (final (k, file) in files.indexed) {
      // L'envoi rend un fichier que rien ne possède : c'est le bloc qui le
      // porte ensuite, et son rang.
      final uploaded = await uploader.uploadUnattached(file);
      if (!mounted) return;
      // Les deux branches rendent un Future<void> : fold exige un même type
      // des deux côtés.
      await uploaded.fold((_) async {}, (fileId) async {
        await addContentImage(
          ref,
          container,
          fileId: fileId,
          at: at == null ? null : at + k,
        );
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
                  text.isEmpty ? context.l10n.contentBlankPage : text,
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
      tooltip: context.l10n.commonAdd,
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
          label: context.l10n.contentPhoto,
          onTap: onAddImages,
        ),
        optionsMenuItem(
          icon: Icons.note_add_outlined,
          label: context.l10n.contentNote,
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
