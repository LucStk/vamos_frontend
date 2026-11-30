import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/app_services/app_services.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_block_editors.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/domain_features/stored_file/injection/injection.dart';

/// Le contenu d'un objet du voyage, à composer : notes et photos dans **une
/// seule** rangée réordonnable.
///
/// On saisit la poignée d'un bloc et on le glisse tout de suite, sans appui
/// long. L'ordre porte le reste : la première photo sert de couverture, la
/// première note de description. Toucher un bloc l'ouvre pour l'écrire ou le
/// retirer ; les deux boutons de fin ajoutent une photo ou une note.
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

class _ContentCarouselPickerState
    extends ConsumerState<ContentCarouselPicker> {
  static const double _tile = 80;
  static const double _gap = 8;

  /// L'ordre montré depuis le relâcher jusqu'à la réponse du serveur : sans
  /// lui la rangée reviendrait à l'ancien ordre le temps du rechargement.
  List<ContentBlock>? _dragged;

  /// Un envoi de photo est en cours : le bouton se fait patienter.
  bool _uploading = false;

  @override
  Widget build(BuildContext context) {
    final blocksAsync = ref.watch(contentBlocksProvider(widget.container));

    ref.listen(contentBlocksProvider(widget.container), (_, next) {
      // Le serveur a répondu : son ordre fait foi, l'ordre local s'effface.
      if (next.isLoading || !next.hasValue || _dragged == null) return;
      setState(() => _dragged = null);
    });

    final blocks = _dragged ?? blocksAsync.value ?? const <ContentBlock>[];
    final theme = Theme.of(context);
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
            footer: Row(
              children: [
                _AddButton(
                  icon: Icons.add_photo_alternate_outlined,
                  tooltip: 'Ajouter une photo',
                  size: _tile,
                  busy: _uploading,
                  onTap: _addImages,
                ),
                const SizedBox(width: _gap),
                _AddButton(
                  icon: Icons.note_add_outlined,
                  tooltip: 'Ajouter une note',
                  size: _tile,
                  onTap: _addNote,
                ),
              ],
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
        const SizedBox(height: 8),
        Text(
          blocks.length > 1
              ? 'Glissez la poignée d’un bloc pour le déplacer : la première '
                    'photo sert de couverture, la première note de '
                    'description. Touchez un bloc pour l’écrire ou le retirer.'
              : 'Ajoutez des photos et des notes : leur ordre est celui que '
                    'verront vos lecteurs.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        // L'éditeur choisit cet ordre : il doit pouvoir le voir rendu comme
        // ses lecteurs le verront.
        if (blocks.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  showContentStory(context, container: widget.container),
              icon: const Icon(Icons.play_circle_outline, size: 18),
              label: const Text('Aperçu'),
            ),
          ),
      ],
    );
  }

  /// `onReorderItem` corrige déjà l'index d'arrivée du retrait du bloc
  /// déplacé, et ne nous appelle pas quand la position ne change pas.
  void _reorder(List<ContentBlock> blocks, int from, int to) {
    final next = [...blocks];
    next.insert(to, next.removeAt(from));
    setState(() => _dragged = next);
    reorderContent(
      ref,
      widget.container,
      blockIds: [for (final block in next) block.id],
    );
  }

  Future<void> _addNote() async {
    final note = await askContentNote(context);
    if (note == null || !mounted) return;
    await addContentNote(
      ref,
      widget.container,
      title: note.title,
      text: note.text,
    );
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
        await addContentImage(ref, widget.container, fileId: fileId);
      });
      if (!mounted) return;
    }
    setState(() => _uploading = false);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = note.title.trim();
    final text = note.text.trim();
    return ColoredBox(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(6),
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
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            Expanded(
              child: Text(
                text.isEmpty ? 'Note vide' : text,
                maxLines: title.isEmpty ? 4 : 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: busy ? null : onTap,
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
                  : Icon(icon, color: scheme.onSurfaceVariant),
            ),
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
