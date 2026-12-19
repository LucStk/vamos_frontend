import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/waypoint/presentation/waypoint_kind_display.dart';
import 'package:vamos_cartographie/ui_kit/inputs/icon_choice_menu.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Catégorie d'un waypoint : un bouton qui affiche le choix courant et ouvre
/// un menu. La fin d'étape s'y règle aussi, à part des catégories.
///
/// Une halte n'est pas une catégorie : elle se cumule avec elle (on peut
/// dormir là *et* y manger), et c'est elle qui décide de l'apparence du
/// marqueur sur la carte. D'où une bascule posée sous la grille, et non une
/// case de plus dedans.
class WaypointKindMenu extends StatelessWidget {
  const WaypointKindMenu({
    super.key,
    required this.selected,
    required this.onChanged,
    this.stay = false,
    this.onStayChanged,
    this.buttonSize = 40,
  });

  final WaypointKind? selected;
  final ValueChanged<WaypointKind?> onChanged;

  /// L'étape est une halte de nuit : la route se découpe en jours ici.
  final bool stay;

  /// Null : la bascule n'apparaît pas (il n'y a pas de quoi la régler).
  final ValueChanged<bool>? onStayChanged;

  final double buttonSize;

  @override
  Widget build(BuildContext context) {
    final stayStyle = WaypointKindStyle.stay;

    return IconChoiceMenu<WaypointKind?>(
      selected: selected,
      buttonSize: buttonSize,
      onChanged: onChanged,
      showsEditHint: true,
      // Une halte l'emporte sur la catégorie, comme sur la carte : le bouton
      // dit d'abord qu'on dort là.
      face: stay
          ? IconChoiceOption(
              value: selected,
              icon: stayStyle.icon,
              label: stayStyle.label(context.l10n),
              color: stayStyle.color,
            )
          : null,
      extraBuilder: onStayChanged == null
          ? null
          : (menuContext) => _StayToggle(
              on: stay,
              onChanged: (value) {
                onStayChanged!(value);
                MenuController.maybeOf(menuContext)?.close();
              },
            ),
      options: [
        for (final s in WaypointKindStyle.selectable)
          IconChoiceOption(
            value: s.kind,
            icon: s.icon,
            label: s.label(context.l10n),
            color: s.color,
          ),
      ],
    );
  }
}

/// La fin d'étape, sous la grille : pleine largeur, avec son nom écrit, là où
/// les catégories ne sont que des icônes. Active, elle se remplit de la
/// couleur de la halte — on ne la confond pas avec un choix de catégorie.
class _StayToggle extends StatelessWidget {
  const _StayToggle({required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = WaypointKindStyle.stay;
    final foreground = on ? Colors.white : style.color;
    const radius = BorderRadius.all(Radius.circular(10));

    return Material(
      color: on ? style.color : theme.colorScheme.surfaceContainerHighest,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: () => onChanged(!on),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Icon(style.icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.stageEnd,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              if (on) Icon(Icons.check, size: 16, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
