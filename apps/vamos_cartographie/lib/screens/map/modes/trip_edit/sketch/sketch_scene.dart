// scene_composition.dart
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/sketch_editor.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/layers/hidden_layers.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/local_match/local_match_item.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/sketch/local_match/local_sketch_match.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/pencil/eraser_item.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/line_draft_items.dart';
import 'package:vamos_cartographie/screens/map/objects/pencil/providers/pencil_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch_trace/sketch_trace.dart';
import 'package:vamos_cartographie/screens/map/objects/pin/providers/pin_item_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/sketch/stored_sketch_items.dart';
import 'package:vamos_cartographie/screens/map/objects/route/route.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/waypoint/waypoint_scene.dart';
import 'package:vamos_cartographie/screens/map/scene/scene_spec.dart';

SceneSpec sketchScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    (ref, cam) => [?ref.watch(sketchOriginItemProvider(tripId, cam))],
    (ref, cam) => [?ref.watch(sketchEndItemProvider(tripId, cam))],
    (ref, cam) => [?ref.watch(pencilItemProvider(cam))],
    (ref, cam) => ref.watch(allPinItemProvider(tripId, cam)),
    // Prototype : le tracé recalé localement, par-dessus le trait.
    // Masqué depuis la barre des calques : rien à montrer.
    (ref, cam) => ref.watch(matchPreviewHiddenProvider)
        ? const []
        : localMatchItems(
            ref.watch(localSketchMatchProvider(cam)).value,
            cam,
            // La mobilité de la portion recalée, et non celle du crayon : on
            // peut en changer sans avoir encore dessiné.
            tint: MobilityAppearances.of(
              ref.watch(
                currentSketchEditorProvider.select((e) => e.matchMobility),
              ),
            ).color,
          ),
    // Hachuré pendant un calcul : ce qui est dessiné n'est pas encore acquis.
    (ref, cam) => _drawsLive(ref)
        ? ref.watch(sketchTraceItemsProvider(ref.watch(modeBusyProvider), cam))
        : const [],
    // Leurs nœuds, et leurs bouts, d'où on les prolonge.
    (ref, cam) => sketchNodeItems(
      ref,
      tripId,
      cam,
      except: _drawsLive(ref)
          ? ref.watch(
              currentSketchEditorProvider.select((e) => e.draft?.target),
            )
          : null,
    ),
    // Les autres tracés gardés restent visibles : on dessine à côté d'eux, et
    // on repasse dessus.
    (ref, cam) => storedSketchItems(
      ref,
      tripId,
      cam,
      // L'arête du tracé vivant : c'est l'engine qui la montre, pas le
      // disque. Son tracé, lui, reste affiché : une branche se dessine à côté
      // de son hôte.
      except: _drawsLive(ref)
          ? ref.watch(
              currentSketchEditorProvider.select((e) => e.draft?.target),
            )
          : null,
    ),
    (ref, cam) => ref.watch(allSegmentItemProvider(tripId, cam)),
  ],
);

/// La gomme en main : la carte de l'édition, et la gomme sous le doigt tant
/// qu'il frotte.
SceneSpec erasingScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => [
      if (ref.watch(sketchEditorProvider(tripId).select((s) => s.rub?.last))
          case final at?)
        EraserItem(worldPosition: at),
    ],
    ...tripEditScene(tripId).layers,
  ],
);

/// L'outil Lignes en main : la carte de l'édition, et la ligne en cours.
SceneSpec liningScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => lineToolItems(ref, tripId, cam),
    ...tripEditScene(tripId).layers,
  ],
);

/// Le tracé en mémoire se dessine vivant tant qu'il change : pas encore
/// gardé, sous le doigt, ou pendant un calcul. Gardé et au repos, la carte le
/// montre tel que le disque le garde, comme les autres tracés : c'est là que
/// le crayon le touche pour le redessiner ou y greffer une branche.
bool _drawsLive(Ref ref) =>
    ref.watch(modeBusyProvider) ||
    ref.watch(
      currentSketchEditorProvider.select(
        (e) => switch (e.draft) {
          null => false,
          final d => d.target == null || d.stroke.isNotEmpty,
        },
      ),
    );
