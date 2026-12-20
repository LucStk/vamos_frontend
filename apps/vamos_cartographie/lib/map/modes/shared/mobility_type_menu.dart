import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/domain_features/trip/presentation/presentation.dart';
import 'package:vamos_cartographie/ui_kit/inputs/icon_choice_menu.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';

/// Type de mobilité : un bouton qui affiche le choix courant et ouvre un menu.
class MobilityTypeMenu extends StatelessWidget {
  const MobilityTypeMenu({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final MobilityType selected;
  final ValueChanged<MobilityType> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconChoiceMenu<MobilityType>(
      selected: selected,
      onChanged: onChanged,
      options: [
        for (final s in MobilityTypeStyle.values)
          IconChoiceOption(
            value: s.type,
            icon: s.icon,
            label: s.label(context.l10n),
            color: s.color,
          ),
      ],
    );
  }
}
