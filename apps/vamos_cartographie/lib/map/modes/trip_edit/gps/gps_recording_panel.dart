import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:map_engine/src/modes/trip_edit/gps/gps_trace_slot.dart';
import 'package:map_engine/src/modes/trip_edit/gps/gps_recording_mode.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/gps/gps_location_feed.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de l'enregistrement GPS.
///
/// Affiche le nombre de points enregistrés, le sélecteur de mobilité, et les
/// boutons Valider / Annuler.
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
      error: mode.failure?.message,
      hint: pointCount == 0
          ? 'Enregistrement GPS en cours…'
          : '$pointCount points enregistrés',
      settings: [
        MobilityTypeMenu(
          selected: mobilityType,
          onChanged: (type) =>
              ref.read(sketchMobilityTypeProvider.notifier).select(type),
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
                  title: 'Annuler l'enregistrement ?',
                  message: 'La trace GPS sera perdue.',
                  confirmLabel: 'Annuler l'enregistrement',
                )
              : null,
        ),
      ],
      primary: ToolAction(
        icon: Icons.check,
        label: 'Enregistrer',
        onPressed: canCommit
            ? () => ref.applyTransition(mode.commit(mobilityType))
            : null,
      ),
    );
  }
}

/// Panneau pendant l'envoi de la trace au serveur.
class GpsCommittingPanel extends StatelessWidget {
  const GpsCommittingPanel({super.key});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Enregistrement de la trace…',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      );
}
