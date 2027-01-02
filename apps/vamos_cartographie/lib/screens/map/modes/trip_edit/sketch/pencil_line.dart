import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_editor/path_editor.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/shared/trip/mobility_type_display.dart';

/// Dans quel calque le crayon dessine (voir [PencilAim]).
final pencilAimProvider = Provider.family<PencilAim?, TripId>(
  (ref, tripId) => PencilAim.of(
    ref.watch(sketchEditorProvider(tripId)),
    ref.watch(storedSketchesProvider(tripId)).value ?? const [],
  ),
);

/// Le nom de [sketch] parmi [sketches] : le sien, ou son numéro.
String layerNameOf(
  AppLocalizations l10n,
  StoredSketch sketch,
  List<StoredSketch> sketches,
) =>
    sketch.title ??
    l10n.layerNumbered(
      numberByBirth(sketch.id.value, [for (final p in sketches) p.id.value]),
    );

/// La ligne qui remplace la barre des calques tant que le crayon est en main :
/// le calque où il dessine, ou ce que le trait en cours va faire.
///
/// Aussi haute que la barre : les outils au-dessus ne bougent pas sous le
/// doigt qui prend ou repose le crayon.
class PencilLine extends ConsumerWidget {
  const PencilLine(this.tripId, {super.key});

  final TripId tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final aim = ref.watch(pencilAimProvider(tripId));
    final sketches = ref.watch(storedSketchesProvider(tripId)).value ?? [];
    final (mobility, drawing) = ref.watch(
      sketchEditorProvider(
        tripId,
      ).select((s) => (s.mobility, s.draft?.stroke.isNotEmpty ?? false)),
    );
    final style = mobility.display;
    final mode = style.label(l10n).toLowerCase();
    String name(Id<StoredSketch> id) =>
        layerNameOf(l10n, sketches.firstWhere((s) => s.id == id), sketches);
    final text = switch (aim) {
      null => l10n.pencilIdle,
      AimContinue(:final sketchId) =>
        drawing
            ? l10n.pencilContinues(name(sketchId))
            : l10n.pencilLayer(name(sketchId), mode),
      AimRedraw(:final sketchId) => l10n.pencilRedraws(name(sketchId)),
      AimNew(from: null) => l10n.pencilNewLayer(mode),
      AimNew(:final from?, atEnd: true) => l10n.pencilNewLayerAfter(
        mode,
        name(from),
      ),
      AimNew(:final from?) => l10n.pencilNewLayerFrom(mode, name(from)),
    };
    return SizedBox(
      height: 60,
      child: Center(
        child: Material(
          elevation: 3,
          color: scheme.surface,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  aim is AimNew ? Icons.add : style.icon,
                  size: 20,
                  color: style.color,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
