import 'package:material_ui/material_ui.dart';

class IconChoiceOption<T> {
  const IconChoiceOption({
    required this.value,
    required this.icon,
    required this.label,
    this.color,
  });

  final T value;
  final IconData icon;
  final String label;
  final Color? color;
}

/// Un bouton qui affiche le choix courant et ouvre une grille d'icônes.
class IconChoiceMenu<T> extends StatelessWidget {
  const IconChoiceMenu({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.columns = 3,
    this.buttonSize = 40,
    this.face,
    this.extraBuilder,
    this.showsEditHint = false,
  }) : assert(options.length > 0);

  final List<IconChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final int columns;
  final double buttonSize;

  /// Ce que montre le bouton, quand ce n'est pas l'option choisie — par
  /// exemple une halte, qui l'emporte sur la catégorie d'une étape.
  final IconChoiceOption<T>? face;

  /// Posé sous la grille, séparé d'elle : une commande qui n'est pas un des
  /// choix. Son `context` est sous le `MenuAnchor`, donc
  /// `MenuController.maybeOf(context)` y referme le menu.
  final Widget Function(BuildContext context)? extraBuilder;

  /// Un petit crayon sous l'icône : ce bouton se change. Les boutons de choix
  /// ne se distinguent pas d'une simple pastille d'état sans ça.
  final bool showsEditHint;

  static const _cell = 48.0;
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = options.firstWhere(
      (o) => o.value == selected,
      orElse: () => options.first,
    );
    final menuWidth = columns * _cell + (columns - 1) * _gap;

    return MenuAnchor(
      style: MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
      ),
      menuChildren: [
        SizedBox(
          width: menuWidth,
          child: Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final option in options)
                SizedBox(
                  width: _cell,
                  height: _cell,
                  // Builder : MenuController.maybeOf a besoin d'un context
                  // situé sous le MenuAnchor.
                  child: Builder(
                    builder: (context) => IconButton(
                      tooltip: option.label,
                      isSelected: option.value == selected,
                      onPressed: () {
                        onChanged(option.value);
                        MenuController.maybeOf(context)?.close();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: option.value == selected
                            ? theme.colorScheme.secondaryContainer
                            : null,
                      ),
                      icon: Icon(option.icon, color: option.color),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (extraBuilder != null) ...[
          const Divider(height: 9, indent: 4, endIndent: 4),
          SizedBox(width: menuWidth, child: Builder(builder: extraBuilder!)),
        ],
      ],
      builder: (context, controller, _) {
        final shown = face ?? current;
        final color = shown.color ?? theme.colorScheme.outline;
        return SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: controller.isOpen ? controller.close : controller.open,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: color),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(child: Icon(shown.icon, color: shown.color, size: 20)),
                  if (showsEditHint)
                    // Posé sur le bord du bas, sur un fond opaque : sans lui
                    // le crayon se perdrait dans le trait de la bordure.
                    Positioned(
                      bottom: -5,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: ColoredBox(
                          color: theme.colorScheme.surface,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Icon(
                              Icons.edit,
                              size: 10,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
