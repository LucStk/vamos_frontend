import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:map_engine/src/modes/trip_edit/annotation/annotation_mode.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Libellés et icônes des types d'annotation.
const _typeLabels = {
  AnnotationType.undocumentedPath: ('Chemin non documenté', Icons.alt_route),
  AnnotationType.impassable: ('Impraticable', Icons.block),
  AnnotationType.hazard: ('Danger', Icons.warning_amber),
  AnnotationType.scenic: ('Point de vue', Icons.landscape),
};

/// Panneau de création d'une annotation de terrain.
///
/// L'utilisateur tape sur la carte pour placer le point, choisit le type
/// d'annotation dans le menu, puis confirme.
@Dependencies([modeSelection, ModeMachine])
class AnnotationPanel extends ConsumerWidget {
  const AnnotationPanel(this.mode, {super.key});

  final AnnotationMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPoint = ref.watch(modeSlotProvider(annotationPointSlot)) != null;
    final (label, _) = _typeLabels[mode.selectedType]!;

    return ToolPanel(
      error: mode.failure?.message,
      hint: hasPoint
          ? 'Annotation : $label'
          : 'Touchez la carte pour placer l\'annotation.',
      settings: [
        // Chips de sélection du type d'annotation.
        for (final type in AnnotationType.values)
          _AnnotationTypeChip(
            type: type,
            selected: type == mode.selectedType,
            onTap: () => ref.applyTransition(mode.selectType(type)),
          ),
      ],
      trailing: [
        ToolAction(
          icon: Icons.arrow_back,
          label: 'Retour',
          onPressed: () => ref.applyTransition(mode.back),
        ),
      ],
      primary: ToolAction(
        icon: Icons.check,
        label: 'Enregistrer',
        onPressed: hasPoint
            ? () => ref.applyTransition(mode.confirm())
            : null,
      ),
    );
  }
}

class _AnnotationTypeChip extends StatelessWidget {
  const _AnnotationTypeChip({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final AnnotationType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = _typeLabels[type]!;
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
