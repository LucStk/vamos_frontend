import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_confrontation_dialog.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_location_feed.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de l'enregistrement GPS.
///
/// Affiche le nombre de points enregistrés, le sélecteur de mobilité, et les
/// boutons En calque / Annuler.
@Dependencies([modeSelection, ModeMachine])
class GpsRecordingPanel extends ConsumerWidget {
  const GpsRecordingPanel(this.mode, {super.key});

  final GpsRecordingMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trace = ref.watch(modeSlotProvider(gpsTraceSlot));
    final mobilityType = ref.watch(sketchMobilityTypeProvider);

    // Active le flux GPS → chaque position est ajoutée à la trace.
    ref.watch(gpsLocationFeedProvider);

    final pointCount = trace?.length ?? 0;
    final canCommit = trace != null && trace.hasSegment;

    return ToolPanel(
      hint: pointCount == 0
          ? 'Enregistrement GPS en cours…'
          : '$pointCount points enregistrés',
      settings: [
        MobilityTypeMenu(
          selected: mobilityType,
          onChanged: (type) => ref.applyTransition(
            editingPlan(mode.tripId, (s) => s.chooseMobility(type)),
          ),
        ),
      ],
      trailing: [
        ToolAction(
          icon: Icons.delete_outline,
          label: 'Annuler',
          destructive: true,
          onPressed: () => ref.applyTransition(mode.discard()),
          confirmation: pointCount > 0
              ? const ToolConfirmation(
                  title: "Annuler l'enregistrement ?",
                  message: 'La trace GPS sera perdue.',
                  confirmLabel: "Annuler l'enregistrement",
                )
              : null,
        ),
      ],
      // La trace en calque : la route ne change pas, la trace se confronte à
      // l'itinéraire suivi.
      primary: ToolAction(
        icon: Icons.layers_outlined,
        label: 'En calque',
        onPressed: canCommit
            ? () async {
                final kept = await recordGpsLayer(
                  ref,
                  context,
                  mode.tripId,
                  trace.points,
                );
                if (kept) ref.applyTransition(mode.discard());
              }
            : null,
      ),
    );
  }
}
