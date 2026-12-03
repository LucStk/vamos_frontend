import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/objects/shared/mobility_runs.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau contextuel de [SelectPlanMode] : sur la portion visée, lui donner
/// une mobilité, la redessiner ou l'effacer ; sur un point, en faire partir
/// une branche.
///
/// Jamais proposés ensemble : une sélection ouverte tient une portion, une
/// sélection fermée tient un point.
///
/// Rien d'autre à proposer qu'ici : le tracé n'est pas de la route, donc il
/// n'y a pas de re-routage, et le supprimer se fait sur l'arête entière depuis
/// l'édition.
@Dependencies([modeSelection, ModeMachine])
class SelectPlanPanel extends ConsumerStatefulWidget {
  const SelectPlanPanel(this.mode, {super.key});

  final SelectPlanMode mode;

  @override
  ConsumerState<SelectPlanPanel> createState() => _SelectPlanPanelState();
}

class _SelectPlanPanelState extends ConsumerState<SelectPlanPanel> {
  /// Choix de l'utilisateur ; null tant qu'il n'a pas touché au menu : on
  /// propose alors la mobilité de la portion visée.
  MobilityType? _chosen;

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final selection = ref.watch(modeSlotProvider(planSelectionSlot));
    final hasPortion = selection != null && !selection.isCollapsed;

    final mobility = _chosen ?? _under(selection) ?? kDefaultMobility;

    return ToolPanel(
      // Toujours une ligne de texte, courte : le panneau garde sa hauteur
      // quand la portion apparaît.
      hint: hasPortion
          ? 'Portion sélectionnée.'
          : 'Ajustez les poignées, ou partez d\'ici.',
      trailing: [
        ToolAction(
          icon: Icons.gesture,
          label: 'Redessiner',
          onPressed: hasPortion
              ? () => ref.applyTransition(mode.redrawPortion())
              : null,
        ),
        ToolAction(
          icon: Icons.content_cut,
          label: 'Effacer',
          destructive: true,
          confirmation: const ToolConfirmation(
            title: 'Effacer cette portion ?',
            message: 'Le tracé sera recousu de part et d\'autre. Le reste du '
                'tracé et la route ne changent pas.',
            confirmLabel: 'Effacer',
          ),
          onPressed: hasPortion
              ? () => ref.applyTransition(mode.erasePortion())
              : null,
        ),
      ],
      settings: [
        MobilityTypeMenu(
          selected: mobility,
          onChanged: (type) => setState(() => _chosen = type),
        ),
      ],
      primary: ToolAction(
        icon: Icons.check,
        label: 'Appliquer',
        onPressed: hasPortion
            ? () => ref.applyTransition(mode.setMobility(mobility))
            : null,
      ),
      secondary: ToolAction(
        icon: Icons.call_split,
        label: "Partir d'ici",
        onPressed: hasPortion
            ? null
            : () => ref.applyTransition(mode.branchHere()),
      ),
    );
  }

  /// La mobilité déjà posée au début de la portion visée, pour que le menu
  /// s'ouvre sur elle et non sur une autre.
  MobilityType? _under(RouteSelection? selection) {
    if (selection == null) return null;
    final plans = ref.watch(storedSketchesProvider(widget.mode.tripId)).value;
    final plan = plans?.where((p) => p.id == widget.mode.planId).firstOrNull;
    final edge = plan?.edges
        .where((e) => e.id == widget.mode.edgeId)
        .firstOrNull;
    if (edge == null) return null;
    return mobilityAt([
      for (final s in edge.mobilities) (s.startIndex, s.value),
    ], selection.start.floor());
  }
}
