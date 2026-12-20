import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/toolbox/tool_panel.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Libellé et icône d'un type d'annotation.
(String, IconData) _typeFace(AppLocalizations l10n, AnnotationType type) =>
    switch (type) {
      AnnotationType.undocumentedPath => (
        l10n.annotationUndocumentedPath,
        Icons.alt_route,
      ),
      AnnotationType.impassable => (l10n.annotationImpassable, Icons.block),
      AnnotationType.hazard => (l10n.annotationHazard, Icons.warning_amber),
      AnnotationType.scenic => (l10n.annotationScenic, Icons.landscape),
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
    final (label, _) = _typeFace(context.l10n, mode.selectedType);

    return ToolPanel(
      error: switch (mode.failure) {
        final failure? => context.l10n.failure(failure),
        null => null,
      },
      hint: hasPoint
          ? context.l10n.annotationHint(label)
          : context.l10n.annotationPlaceHint,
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
          label: context.l10n.commonBack,
          onPressed: () => ref.applyTransition(mode.back),
        ),
      ],
      primary: ToolAction(
        icon: Icons.check,
        label: context.l10n.commonSave,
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
    final (label, icon) = _typeFace(context.l10n, type);
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
