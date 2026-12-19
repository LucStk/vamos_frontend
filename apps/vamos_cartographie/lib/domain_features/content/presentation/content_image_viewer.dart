import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/domain_features/content/presentation/content_block_editors.dart';
import 'package:vamos_cartographie/domain_features/stored_file/injection/injection.dart';
import 'package:vamos_cartographie/domain_features/stored_file/presentation/image_editor.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Ouvre la photo d'un bloc en grand, pour son auteur : on peut l'agrandir
/// du doigt, la retoucher dans l'éditeur habituel (recadrer, tourner…),
/// écrire sa légende ou la retirer.
Future<void> showContentImage(
  BuildContext context, {
  required ContentContainer container,
  required ImageBlock block,
}) => showDialog<void>(
  context: context,
  builder: (_) => _ImageViewer(container: container, block: block),
);

class _ImageViewer extends ConsumerStatefulWidget {
  const _ImageViewer({required this.container, required this.block});

  final ContentContainer container;
  final ImageBlock block;

  @override
  ConsumerState<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends ConsumerState<_ImageViewer> {
  /// La retouche s'envoie : les boutons se font patienter.
  bool _saving = false;

  /// Le bloc tel que le serveur le connaît maintenant : sa légende a pu
  /// changer depuis l'ouverture.
  ImageBlock _current(List<ContentBlock>? blocks) =>
      blocks
          ?.whereType<ImageBlock>()
          .where((b) => b.id == widget.block.id)
          .firstOrNull ??
      widget.block;

  ImageBlock get _block =>
      _current(ref.read(contentBlocksProvider(widget.container)).value);

  Future<void> _edit() async {
    final edited = await editImage(context, url: _block.url);
    if (edited == null || !mounted) return;

    setState(() => _saving = true);
    final uploaded = await ref
        .read(storedFileStoreProvider.notifier)
        .uploadUnattached(edited);
    final replaced = await uploaded.fold(
      (failure) async => false,
      (fileId) async => (await replaceContentImage(
        ref,
        widget.container,
        _block,
        fileId: fileId,
      )).isRight(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (replaced) {
      // Le bloc retouché en remplace un autre : on revient à la grille, qui
      // le montre déjà.
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.contentEditSaveFailed)),
      );
    }
  }

  Future<void> _caption() => editContentBlock(
    context,
    ref,
    container: widget.container,
    block: _block,
  );

  Future<void> _remove() async {
    final removed = await askRemoveContentBlock(
      context,
      ref,
      container: widget.container,
      block: _block,
    );
    if (removed && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final block = _current(
      ref.watch(contentBlocksProvider(widget.container)).value,
    );
    final caption = block.caption.trim();
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Image.network(
                  block.url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    tooltip: context.l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  if (_saving)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else ...[
                    IconButton(
                      icon: const Icon(Icons.tune, color: Colors.white),
                      tooltip: context.l10n.contentRetouch,
                      onPressed: _edit,
                    ),
                    IconButton(
                      icon: const Icon(Icons.short_text, color: Colors.white),
                      tooltip: context.l10n.contentCaption,
                      onPressed: _caption,
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                      tooltip: context.l10n.commonRemove,
                      onPressed: _remove,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (caption.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
