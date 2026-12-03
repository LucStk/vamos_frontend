import 'package:material_ui/material_ui.dart';

/// Demande le nom d'un tracé gardé.
///
/// Rend le nom saisi (vide pour le retirer), ou null si l'utilisateur referme
/// le dialog — on ne touche alors à rien.
Future<String?> showPlanTitleDialog(
  BuildContext context, {
  String? current,
}) => showDialog<String>(
  context: context,
  builder: (_) => _PlanTitleDialog(current: current),
);

class _PlanTitleDialog extends StatefulWidget {
  const _PlanTitleDialog({this.current});
  final String? current;

  @override
  State<_PlanTitleDialog> createState() => _PlanTitleDialogState();
}

class _PlanTitleDialogState extends State<_PlanTitleDialog> {
  late final _controller = TextEditingController(text: widget.current ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nommer ce tracé'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      decoration: const InputDecoration(
        labelText: 'Nom du tracé',
        hintText: 'Par la côte',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Nommer')),
    ],
  );
}
