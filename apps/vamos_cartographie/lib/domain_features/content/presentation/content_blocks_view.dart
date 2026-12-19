import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_story_view.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le contenu d'un objet du voyage, en lecture : images et notes à la suite,
/// dans l'ordre choisi par l'éditeur.
///
/// Les images qui se suivent sont regroupées en une rangée de vignettes, une
/// note prend toute la largeur : l'ordre est respecté, sans qu'une suite de
/// photos occupe une pleine hauteur chacune.
///
/// Toucher un bloc ouvre la story du contenant à ce bloc.
class ContentBlocksView extends ConsumerWidget {
  const ContentBlocksView({
    super.key,
    required this.container,
    this.emptyHint,
  });

  final ContentContainer container;
  /// Par défaut « Aucun contenu ».
  final String? emptyHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final blocks = ref.watch(contentBlocksProvider(container));

    return blocks.when(
      // Rien pendant le chargement : la fiche s'ouvre déjà avec son en-tête et
      // ses statistiques, un indicateur de plus ferait clignoter.
      loading: () => const SizedBox.shrink(),
      error: (_, _) => _Hint(context.l10n.contentUnavailable, theme: theme),
      data: (blocks) => blocks.isEmpty
          ? _Hint(emptyHint ?? context.l10n.contentEmpty, theme: theme)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _rows(
                blocks,
                theme,
                (block) => showContentStory(
                  context,
                  container: container,
                  initialIndex: blocks.indexOf(block),
                ),
              ),
            ),
    );
  }

  /// Découpe la suite de blocs en rangées : une rangée de vignettes par suite
  /// d'images, une rangée par note. [open] ouvre la story sur le bloc touché.
  List<Widget> _rows(
    List<ContentBlock> blocks,
    ThemeData theme,
    void Function(ContentBlock block) open,
  ) {
    final rows = <Widget>[];
    final pending = <ImageBlock>[];

    void flushImages() {
      if (pending.isEmpty) return;
      rows.add(_Thumbnails(images: List.of(pending), onOpen: open));
      pending.clear();
    }

    for (final block in blocks) {
      switch (block) {
        case ImageBlock():
          pending.add(block);
        case NoteBlock():
          flushImages();
          if (!block.isEmpty) {
            rows.add(_Note(block, theme: theme, onOpen: open));
          }
      }
    }
    flushImages();

    return [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const SizedBox(height: 16),
        row,
      ],
    ];
  }
}

class _Thumbnails extends StatelessWidget {
  const _Thumbnails({required this.images, required this.onOpen});

  final List<ImageBlock> images;
  final void Function(ContentBlock block) onOpen;

  static const _size = 80.0;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final image in images)
        GestureDetector(
          key: ValueKey(image.id),
          onTap: () => onOpen(image),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              image.url,
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              errorBuilder: (context, _, _) => _Broken(size: _size),
            ),
          ),
        ),
    ],
  );
}

class _Broken extends StatelessWidget {
  const _Broken({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Icon(
      Icons.broken_image_outlined,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.note, {required this.theme, required this.onOpen});

  final NoteBlock note;
  final ThemeData theme;
  final void Function(ContentBlock block) onOpen;

  @override
  Widget build(BuildContext context) {
    final title = note.title.trim();
    final text = note.text.trim();
    return GestureDetector(
      onTap: () => onOpen(note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Le titre est facultatif : beaucoup de notes n'en ont pas.
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
          ],
          if (text.isNotEmpty) Text(text, style: theme.textTheme.prose),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.label, {required this.theme});

  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
    ),
  );
}
