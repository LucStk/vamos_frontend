import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Ouvre la story d'un contenant : son contenu plein écran, un bloc à la fois,
/// dans l'ordre choisi par l'éditeur.
///
/// On avance en touchant l'écran, on recule en glissant vers la droite ; passé
/// le dernier bloc, la story se ferme. Une story par contenant : celle du jour
/// qu'on regarde, pas celle du voyage entier.
///
/// [initialIndex] : le bloc par lequel commencer, tel qu'on l'a touché dans la
/// fiche.
Future<void> showContentStory(
  BuildContext context, {
  required ContentContainer container,
  int initialIndex = 0,
}) => showDialog<void>(
  context: context,
  builder: (_) => _Story(container: container, initialIndex: initialIndex),
);

/// Le bouton qui joue le contenu d'un contenant comme le verront ses
/// lecteurs : l'éditeur choisit l'ordre, il doit pouvoir le voir rendu.
class ContentPreviewButton extends StatelessWidget {
  const ContentPreviewButton({super.key, required this.container});

  final ContentContainer container;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => showContentStory(context, container: container),
    icon: const Icon(Icons.play_circle_outline, size: 18),
    label: Text(context.l10n.contentPreview),
  );
}

class _Story extends ConsumerStatefulWidget {
  const _Story({required this.container, required this.initialIndex});

  final ContentContainer container;
  final int initialIndex;

  @override
  ConsumerState<_Story> createState() => _StoryState();
}

class _StoryState extends ConsumerState<_Story> {
  /// Vitesse, en pixels par seconde, à partir de laquelle un glissement
  /// latéral change de bloc. En dessous, c'est une hésitation, pas un geste.
  static const double _flickVelocity = 200;

  late int _index = widget.initialIndex;

  void _go(int to, int count) {
    // Au-delà du dernier : la story est finie.
    if (to >= count) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index = to.clamp(0, count - 1));
  }

  @override
  Widget build(BuildContext context) {
    final asyncBlocks = ref.watch(contentBlocksProvider(widget.container));

    // Le contenu se demande à l'ouverture : au premier cadre il n'est pas
    // encore là. Confondre « pas encore chargé » et « vide » refermait la
    // story aussitôt ouverte, et l'appui semblait sans effet.
    if (asyncBlocks.isLoading && !asyncBlocks.hasValue) {
      return const Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final blocks = asyncBlocks.value ?? const <ContentBlock>[];

    if (blocks.isEmpty) {
      // Là, c'est vraiment vide : le contenu a disparu pendant la lecture, ou
      // le voyage n'en a pas. Rien à faire défiler.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }

    final index = _index.clamp(0, blocks.length - 1);

    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: GestureDetector(
        onTap: () => _go(index + 1, blocks.length),
        onHorizontalDragEnd: (details) {
          final dx = details.velocity.pixelsPerSecond.dx;
          if (dx > _flickVelocity) {
            _go(index - 1, blocks.length);
          } else if (dx < -_flickVelocity) {
            _go(index + 1, blocks.length);
          }
        },
        child: Stack(
          children: [
            Positioned.fill(child: _Page(block: blocks[index])),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Progress(
                          count: blocks.length,
                          current: index,
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.commonClose,
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La barre du haut : un segment par bloc, pleins ceux déjà vus.
class _Progress extends StatelessWidget {
  const _Progress({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: i <= current ? Colors.white : Colors.white30,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    ],
  );
}

/// Un bloc, plein écran : une photo au plus grand que l'écran permet, ou une
/// note centrée.
class _Page extends StatelessWidget {
  const _Page({required this.block});

  final ContentBlock block;

  @override
  Widget build(BuildContext context) => switch (block) {
    final ImageBlock image => _ImagePage(image: image),
    final NoteBlock note => _NotePage(note: note),
  };
}

class _ImagePage extends StatelessWidget {
  const _ImagePage({required this.image});

  final ImageBlock image;

  @override
  Widget build(BuildContext context) {
    final caption = image.caption.trim();

    return Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: Image.network(
              image.url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 48,
              ),
            ),
          ),
        ),
        if (caption.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                  child: Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NotePage extends StatelessWidget {
  const _NotePage({required this.note});

  final NoteBlock note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = note.title.trim();
    final text = note.text.trim();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
        child: Center(
          // Une note peut être longue : elle défile, le reste de l'écran
          // continuant de faire avancer la story.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (text.isNotEmpty)
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
