import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_block.dart';
import 'package:vamos_cartographie/domain_features/content/domain/content_container.dart';
import 'package:vamos_cartographie/domain_features/content/injection/content_providers.dart';
import 'package:vamos_cartographie/ui_kit/theme/theme.dart';
import 'package:vamos_cartographie/ui_kit/views/paper_lines.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le contenu d'une note : son titre, facultatif, et son texte.
typedef NoteDraft = ({String title, String text});

/// Ce qu'une boîte rend quand on y a demandé le retrait du bloc. Les boîtes
/// rendent sinon de quoi enregistrer, ou null si rien n'a changé.
class _Remove {
  const _Remove();
}

const _remove = _Remove();

/// Demande une note à écrire. Null si l'utilisateur n'écrit rien : une note
/// entièrement vide n'a rien à enregistrer.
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
    await askRemoveContentBlock(
      context,
      ref,
      container: container,
      block: block,
    );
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

/// Demande confirmation, puis retire [block]. Rend vrai s'il a été retiré.
Future<bool> askRemoveContentBlock(
  BuildContext context,
  WidgetRef ref, {
  required ContentContainer container,
  required ContentBlock block,
}) async {
  final isImage = block is ImageBlock;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        isImage
            ? context.l10n.contentRemovePhotoTitle
            : context.l10n.contentRemoveNoteTitle,
      ),
      content: Text(
        isImage
            ? context.l10n.contentRemovePhotoMessage
            : context.l10n.contentRemoveNoteMessage,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.commonRemove),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  final removed = await removeContentBlock(ref, container, block.id);
  return removed.isRight();
}

/// Une page de carnet : son papier, sa marge, et dans le coin de quoi la
/// refermer (ou l'arracher). On n'y renonce pas à ce qu'on vient d'écrire :
/// la refermer le garde, par la croix comme par le geste de retour — c'est
/// [onClose] qui décide alors quoi rendre.
///
/// Au clavier, Entrée la referme aussi, en gardant ce qui est écrit ;
/// Maj+Entrée passe à la ligne. Le clavier d'un téléphone, lui, ne passe pas
/// par là : son retour à la ligne reste un retour à la ligne.
class _PaperPage extends StatelessWidget {
  const _PaperPage({
    required this.children,
    required this.onClose,
    this.onRemove,
  });

  /// Le titre, le texte : empilés sur la page.
  final List<Widget> children;

  /// Referme la page. Doit se terminer par un `Navigator.pop`.
  final VoidCallback onClose;

  /// Arrache la page ; null quand elle n'existe pas encore.
  final VoidCallback? onRemove;

  /// Où passe la marge, et où commence donc ce qu'on écrit.
  static const _margin = 28.0;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    return PopScope(
      // Le geste de retour et le tap à côté ferment la page comme la croix.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): onClose,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): onClose,
        },
        child: Dialog(
          clipBehavior: Clip.antiAlias,
          // Le papier : la plus claire des surfaces du thème.
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: PaperLines(
              margin: _margin,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Haut de page : rien d'écrit, juste les deux gestes.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (remove != null)
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: context.l10n.commonRemove,
                          visualDensity: VisualDensity.compact,
                          onPressed: remove,
                        ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: context.l10n.commonClose,
                        visualDensity: VisualDensity.compact,
                        onPressed: onClose,
                      ),
                    ],
                  ),
                  // Une page bien remplie défile, elle ne déborde pas.
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        left: _margin + 12,
                        right: 20,
                        bottom: 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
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

/// Le titre d'une page : on écrit par-dessus, sans champ autour de lui, comme
/// le titre d'une fiche.
class _PageTitleField extends StatelessWidget {
  const _PageTitleField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: 255,
    style: Theme.of(context).textTheme.heading,
    decoration: InputDecoration(
      border: InputBorder.none,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      counterText: '',
      hintText: context.l10n.contentTitleHint,
    ),
  );
}

/// Ce qu'on écrit sur la page, posé sur ses lignes.
class _PageTextField extends StatelessWidget {
  const _PageTextField({
    required this.controller,
    required this.hint,
    required this.minLines,
    this.maxLength,
  });

  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final style =
        Theme.of(context).textTheme.prose ?? const TextStyle(height: 1.5);
    return PaperLines(
      // Les lignes du papier sont celles du texte : il repose dessus.
      lineHeight: (style.fontSize ?? 14) * (style.height ?? 1.5),
      child: TextField(
        controller: controller,
        style: style,
        minLines: minLines,
        maxLines: null,
        maxLength: maxLength,
        keyboardType: TextInputType.multiline,
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          counterText: '',
          hintText: hint,
        ),
      ),
    );
  }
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

  /// Referme la page en gardant ce qui y est écrit. Rien à enregistrer si
  /// elle est vide, ou si rien n'a bougé.
  void _close() {
    final draft = (title: _title.text.trim(), text: _text.text.trim());
    final initial = widget.initial;
    final nothing = draft.title.isEmpty && draft.text.isEmpty;
    final unchanged =
        initial != null &&
        initial.title.trim() == draft.title &&
        initial.text.trim() == draft.text;
    Navigator.of(context).pop(nothing || unchanged ? null : draft);
  }

  @override
  Widget build(BuildContext context) => _PaperPage(
    onClose: _close,
    onRemove: widget.initial == null
        ? null
        : () => Navigator.of(context).pop(_remove),
    children: [
      _PageTitleField(controller: _title),
      const SizedBox(height: 8),
      _PageTextField(
        controller: _text,
        hint: context.l10n.contentNoteHint,
        minLines: 6,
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

  void _close() {
    final caption = _caption.text.trim();
    Navigator.of(
      context,
    ).pop(caption == widget.initial.trim() ? null : caption);
  }

  @override
  Widget build(BuildContext context) => _PaperPage(
    onClose: _close,
    onRemove: () => Navigator.of(context).pop(_remove),
    children: [
      _PageTextField(
        controller: _caption,
        hint: context.l10n.contentCaptionHint,
        minLines: 2,
        maxLength: 200,
      ),
    ],
  );
}
