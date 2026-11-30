import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';

/// Le contenu d'une note : son titre, facultatif, et son texte.
typedef NoteDraft = ({String title, String text});

/// Ce qu'une boîte rend quand on y a demandé le retrait du bloc. Les boîtes
/// rendent sinon de quoi enregistrer, ou null si l'on renonce.
class _Remove {
  const _Remove();
}

const _remove = _Remove();

/// Demande une note à écrire. Null si l'utilisateur renonce, ou ne saisit
/// rien : une note entièrement vide n'a rien à enregistrer.
Future<NoteDraft?> askContentNote(BuildContext context) async {
  final result = await showDialog<Object>(
    context: context,
    builder: (context) => const _NoteDialog(),
  );
  return result is NoteDraft ? result : null;
}

/// Ouvre un bloc : on y écrit sa note, ou la légende de sa photo, et on peut
/// le retirer.
Future<void> editContentBlock(
  BuildContext context,
  WidgetRef ref, {
  required ContentContainer container,
  required ContentBlock block,
}) async {
  final result = await showDialog<Object>(
    context: context,
    // Les motifs lient la valeur narrowée plutôt que de compter sur la
    // promotion : `block` traverse une closure.
    builder: (context) => switch (block) {
      final NoteBlock note => _NoteDialog(
        initial: (title: note.title, text: note.text),
      ),
      final ImageBlock image => _CaptionDialog(initial: image.caption),
    },
  );
  if (result == null || !context.mounted) return;

  if (result is _Remove) {
    await _askRemove(context, ref, container: container, block: block);
    return;
  }
  switch (result) {
    case NoteDraft draft:
      await setContentNote(
        ref,
        container,
        block.id,
        title: draft.title,
        text: draft.text,
      );
    case String caption:
      await setContentCaption(ref, container, block.id, caption: caption);
  }
}

Future<void> _askRemove(
  BuildContext context,
  WidgetRef ref, {
  required ContentContainer container,
  required ContentBlock block,
}) async {
  final isImage = block is ImageBlock;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isImage ? 'Retirer la photo ?' : 'Retirer la note ?'),
      content: Text(
        isImage
            ? 'La photo sera supprimée du voyage.'
            : 'Le texte de cette note sera perdu.',
      ),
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
  if (confirmed != true) return;
  await removeContentBlock(ref, container, block.id);
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({this.initial});

  /// Null à la création : il n'y a alors rien à retirer.
  final NoteDraft? initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _text = TextEditingController(text: widget.initial?.text ?? '');

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Nouvelle note' : 'Note'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _title,
          maxLength: 255,
          decoration: const InputDecoration(
            labelText: 'Titre',
            // Beaucoup de notes n'en ont pas : on le dit plutôt que de le
            // laisser deviner.
            helperText: 'Facultatif',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _text,
          maxLines: 6,
          minLines: 3,
          decoration: const InputDecoration(labelText: 'Texte'),
        ),
      ],
    ),
    actions: [
      if (widget.initial != null)
        TextButton(
          onPressed: () => Navigator.of(context).pop(_remove),
          child: const Text('Retirer'),
        ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          final draft = (title: _title.text.trim(), text: _text.text.trim());
          Navigator.of(
            context,
          ).pop(draft.title.isEmpty && draft.text.isEmpty ? null : draft);
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog({required this.initial});

  final String initial;

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  late final _caption = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Légende'),
    content: TextField(
      controller: _caption,
      maxLength: 200,
      maxLines: 2,
      decoration: const InputDecoration(helperText: 'Vide pour l’effacer'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(_remove),
        child: const Text('Retirer'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_caption.text.trim()),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
