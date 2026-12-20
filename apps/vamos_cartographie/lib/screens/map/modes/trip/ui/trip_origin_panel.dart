import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/modes/trip/ui/trip_notebook.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/sheets/sheet_metrics.dart';
import 'package:vamos_cartographie/screens/map/ui/chrome/toolbox/tool_panel.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';

/// Le voyage n'a encore que son départ : de quoi le déplacer, ou commencer à
/// tracer depuis lui.
///
/// Posé au-dessus du carnet, qu'il laisse intact : on peut toujours
/// l'ouvrir. Un lieu cherché pose le curseur, dont le panneau
/// propose alors d'y aller ; toucher la carte, lui, ramène à l'exploration.
@Dependencies([modeSelection, ModeMachine])
class TripOriginPanel extends ConsumerWidget {
  const TripOriginPanel({super.key, required this.mode});

  final TripReadyMode mode;

  void _sketch(WidgetRef ref) {
    final origin = ref
        .read(routeStoreProvider(mode.tripId))
        .route
        ?.current
        .startPoint;
    if (origin == null) return;
    final point = ref.read(mapCameraProvider).latLngToWorldOffset(origin);
    ref.applyTransition(mode.sketchFromOrigin(point));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            12,
            0,
            12,
            TripNotebookSheet.clearance + 12,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSheetMaxWidth),
            child: Material(
              elevation: kSheetElevation,
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ToolPanel(
                  hint: context.l10n.originOnlyHint,
                  secondary: ToolAction(
                    icon: Icons.open_with,
                    label: context.l10n.originMove,
                    onPressed: () => ref.applyTransition(mode.moveOrigin),
                  ),
                  primary: ToolAction(
                    icon: Icons.draw,
                    label: context.l10n.originTraceFrom,
                    onPressed: () => _sketch(ref),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
