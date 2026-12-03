import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_engine/map_engine.dart';

import 'package:riverpod_annotation/experimental/scope.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/map/modes/shared/mobility_type_menu.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/local_sketch_match.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/providers/sketch_mobility_type_provider.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_elevation.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/sketch_ways.dart';
import 'package:vamos_cartographie/map/ui/chrome/toolbox/tool_panel.dart';

/// Panneau de la saisie du tracé : dessiner, effacer, annuler, puis ajouter
/// tel quel ou confier au routeur.
///
/// Les trois états de l'outil « Tracer » ont chacun leur panneau, tous sous la
/// même clé de dock : on passe de l'un à l'autre sans fondu.
@Dependencies([modeSelection, ModeMachine])
class SketchEditionPanel extends ConsumerWidget {
  const SketchEditionPanel(this.mode, {super.key});

  final SketchEdition mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un calcul est en route : rien d'autre à proposer que de l'annuler.
    if (ref.watch(modeBusyProvider)) return const SketchWaitingPanel();

    final plan = ref.watch(currentPlanProvider);
    final draft = plan.draft;
    final mobilityType = ref.watch(sketchMobilityTypeProvider);
    final cursor = ref.watch(modeSlotProvider(searchResultMarkerSlot));

    // Un curseur : on propose d'y générer une route (depuis le crayon s'il y en
    // a un, depuis la fin de la route sinon), ou d'y créer une étape.
    if (cursor != null) {
      return CursorPanel(
        tripId: mode.tripId,
        cursor: cursor,
        canTrace: true,
        canCreateWaypoint: true,
        pencil: draft,
        error: draft?.lastFailure?.message,
      );
    }

    // Une branche part d'un tracé qui n'est pas encore de la route : le
    // serveur n'a rien où l'accrocher (`EditRoute` le refuse). On le dit ici
    // plutôt que de laisser le refus arriver après le calcul.
    final isBranch = draft?.isBranch ?? false;

    // Un redessin ne s'ajoute pas non plus : il remplace une portion d'un
    // tracé gardé, et c'est l'éditeur qui l'écrit à chaque geste.
    final isRedraw = plan.redraw != null;

    // `validate` ignore un tracé sans segment : on désactive.
    final canValidate =
        draft != null && draft.hasSegment && !isBranch && !isRedraw;

    // Prototype : le recalage local du tracé, une fois calculé pour le tracé
    // tel qu'il est (pas pendant un recalcul).
    final camera = ref.watch(mapCameraProvider);
    final localMatch = ref.watch(localSketchMatchProvider(camera));
    final snap = localMatch.isLoading ? null : localMatch.value;

    return ToolPanel(
      error: draft?.lastFailure?.message,
      hint: switch (draft) {
        null => 'Faites glisser depuis la route pour tracer la suite.',
        _ when isRedraw =>
          'Portion redessinée, gardée à chaque geste. « Effacer » la rend '
              'telle qu\'elle était.',
        _ when isBranch =>
          'Cette branche part d\'un tracé : ajoutez-le au voyage avant elle.',
        _ => null,
      },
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
          icon: Icons.undo,
          label: 'Annuler',
          onPressed: draft != null && draft.canUndo
              ? () => ref.applyTransition(mode.undo())
              : null,
        ),
        ToolAction(
          icon: Icons.redo,
          label: 'Rétablir',
          onPressed: draft != null && draft.canRedo
              ? () => ref.applyTransition(mode.redo())
              : null,
        ),
        if (kLocalSketchMatchPreview)
          ToolAction(
            icon: Icons.auto_fix_high,
            label: 'Recaler sur les voies',
            // Ne porte que sur la portion en cours : un tracé qui mêle
            // plusieurs mobilités garde les précédentes.
            onPressed: snap != null && snap.stats.matchedLength > 0
                ? () => ref.applyTransition(
                    mode.snap(sketchSectionsOf(snap, camera)),
                  )
                : null,
          ),
        ToolAction(
          icon: Icons.backspace_outlined,
          label: 'Effacer',
          destructive: true,
          onPressed: draft == null
              ? null
              : () => ref.applyTransition(mode.clearTrace()),
        ),
      ],
      secondary: ToolAction(
        icon: Icons.alt_route,
        label: 'Calculer',
        onPressed: canValidate
            ? () => ref.applyTransition(mode.preview(mobilityType))
            : null,
      ),
      primary: ToolAction(
        icon: Icons.check,
        label: 'Ajouter',
        onPressed: canValidate
            ? () => ref.applyTransition(mode.validateFreehand(mobilityType))
            : null,
      ),
    );
  }
}

/// Itinéraire prévisualisé : le valider, le supprimer, revenir au tracé, en
/// demander un autre avec une autre mobilité, ou le prolonger jusqu'au curseur.
@Dependencies([modeSelection, ModeMachine])
class SketchPreviewPanel extends ConsumerWidget {
  const SketchPreviewPanel(this.mode, {super.key});

  final SketchPreviewing mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(modeBusyProvider)) return const SketchWaitingPanel();

    final mobilityType = ref.watch(sketchMobilityTypeProvider);
    final cursor = ref.watch(modeSlotProvider(searchResultMarkerSlot));

    // Un curseur : on propose d'y prolonger l'itinéraire, depuis le crayon.
    if (cursor != null) {
      return CursorPanel(
        tripId: mode.tripId,
        cursor: cursor,
        canTrace: true,
        pencil: ref.watch(currentPlanProvider).draft,
        error: mode.error?.message,
      );
    }

    final panel = ToolPanel(
      error: mode.error?.message,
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
          icon: Icons.refresh,
          label: 'Recalculer',
          onPressed: () => ref.applyTransition(mode.recalculate(mobilityType)),
        ),
        ToolAction(
          icon: Icons.delete_outline,
          label: 'Supprimer l’itinéraire',
          destructive: true,
          onPressed: () => ref.applyTransition(mode.delete()),
        ),
      ],
      secondary: ToolAction(
        icon: Icons.edit_outlined,
        label: 'Modifier le tracé',
        onPressed: () => ref.applyTransition(mode.backToSketch()),
      ),
      primary: ToolAction(
        icon: Icons.check,
        label: 'Ajouter',
        onPressed: () => ref.applyTransition(mode.commit()),
      ),
    );

    // Le profil d'élévation et le type de route, en bas du panneau.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel,
        SketchElevation(
          tripId: mode.tripId,
          proposalId: mode.preview.proposalId,
          mobility: mobilityType,
        ),
        SketchWays(
          tripId: mode.tripId,
          proposalId: mode.preview.proposalId,
          mobility: mobilityType,
        ),
      ],
    );
  }
}

/// Panneau du calcul en cours : rien à faire, sinon annuler.
///
/// Annuler lève l'attente : celui qui a lancé le calcul ne reconnaîtra plus
/// son jeton et ignorera sa réponse. On reste où l'on est, avec son tracé.
@Dependencies([modeSelection, ModeMachine])
class SketchWaitingPanel extends ConsumerWidget {
  const SketchWaitingPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          'Calcul de l’itinéraire…',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      TextButton(
        onPressed: () => ref.applyTransition(Transition.stay().cancelling()),
        child: const Text('Annuler'),
      ),
    ],
  );
}
