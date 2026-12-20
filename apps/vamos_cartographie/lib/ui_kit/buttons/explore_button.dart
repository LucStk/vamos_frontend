import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

class ExploreButton extends StatelessWidget {
  final VoidCallback onPressed;
  const ExploreButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.map_outlined, size: 16),
      label: Text(context.l10n.commonExplore),
    );
  }
}
