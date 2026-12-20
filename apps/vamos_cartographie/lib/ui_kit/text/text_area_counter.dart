import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class TextAreaWithCounter extends StatefulWidget {
  final String initialValue;
  final void Function(String) onChanged;
  final bool readOnly;

  const TextAreaWithCounter({
    super.key,
    this.initialValue = '',
    required this.onChanged,
    this.readOnly = false,
  });

  @override
  State<TextAreaWithCounter> createState() => _TextAreaWithCounterState();
}

class _TextAreaWithCounterState extends State<TextAreaWithCounter> {
  late final TextEditingController _controller;
  final int _maxLength = 500;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller,
      readOnly: widget.readOnly,
      maxLines: 4,
      maxLength: widget.readOnly ? null : _maxLength,
      decoration: InputDecoration(
        labelText: context.l10n.descriptionLabel,
        hintText: widget.readOnly ? null : context.l10n.waypointDescriptionHint,
        alignLabelWithHint: true,
        filled: widget.readOnly,
        fillColor: scheme.surfaceContainerLow,
        counter: widget.readOnly
            ? const SizedBox.shrink()
            : ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) {
                  return Text(
                    context.l10n.charactersCount(value.text.length, _maxLength),
                    style: TextStyle(
                      color: value.text.length >= _maxLength
                          ? scheme.error
                          : scheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
      ),
      onChanged: widget.readOnly
          ? null
          : (value) {
              setState(() {});
              widget.onChanged(value);
            },
    );
  }
}
