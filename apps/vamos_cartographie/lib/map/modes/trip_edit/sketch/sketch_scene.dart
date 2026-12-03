// scene_composition.dart
import 'package:map_engine/map_engine.dart';
import 'package:riverpod/riverpod.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/proposal_ways_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/local_match_item.dart';
import 'package:vamos_cartographie/map/modes/trip_edit/sketch/local_match/local_sketch_match.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/localization_item_provider.dart';
import 'package:vamos_cartographie/map/objects/annotations/providers/search_result_item_provider.dart';
import 'package:vamos_cartographie/map/objects/pencil/providers/pencil_item_provider.dart';
import 'package:vamos_cartographie/map/objects/route/segment/appearance/mobility_appearance.dart';
import 'package:vamos_cartographie/map/objects/sketch_trace/sketch_trace.dart';
import 'package:vamos_cartographie/map/objects/pin/providers/pin_item_provider.dart';
import 'package:vamos_cartographie/map/objects/plan/stored_plan_items.dart';
import 'package:vamos_cartographie/map/objects/route/route.dart';
import 'package:vamos_cartographie/map/scene/scene_spec.dart';

SceneSpec sketchScene(TripId tripId) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    (ref, cam) => [?ref.watch(sketchOriginItemProvider(tripId, cam))],
    (ref, cam) => [?ref.watch(sketchEndItemProvider(tripId, cam))],
    (ref, cam) => [?ref.watch(pencilItemProvider(cam))],
    (ref, cam) => ref.watch(allPinItemProvider(tripId, cam)),
    // Prototype : le tracé recalé localement, par-dessus le trait.
    (ref, cam) => localMatchItems(
      ref.watch(localSketchMatchProvider(cam)).value,
      cam,
      // La mobilité de la portion recalée, et non celle du crayon : on peut
      // en changer sans avoir encore dessiné.
      tint: MobilityAppearances.of(
        ref.watch(currentPlanProvider.select((e) => e.matchMobility)),
      ).color,
    ),
    // Hachuré pendant un calcul : ce qui est dessiné n'est pas encore acquis.
    (ref, cam) =>
        ref.watch(sketchTraceItemsProvider(ref.watch(modeBusyProvider), cam)),
    // Les autres plans gardés restent visibles : on dessine à côté d'eux.
    (ref, cam) => storedPlanItems(
      ref,
      tripId,
      cam,
      // L'arête du tracé en cours : c'est l'engine qui en montre la version
      // vivante, pas le disque. Son plan, lui, reste affiché : une branche se
      // dessine à côté de son hôte.
      except: ref.watch(
        currentPlanProvider.select((e) => e.draft?.target),
      ),
    ),
    (ref, cam) => ref.watch(allSegmentItemProvider(tripId, cam)),
  ],
);

SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(tripEndItemProvider(tripId, cam))],
    (ref, cam) => [?ref.watch(tripOriginItemProvider(tripId, cam))],
    (ref, cam) => ref.watch(sketchTraceItemsProvider(true, cam)),
    (ref, cam) => ref.watch(allSegmentItemProvider(tripId, cam)),
  ],
);

/// Route actuelle (dessous) et portion que produirait le tracé (dessus), en
/// style sketch : rien n'est encore ajouté à la route. Le crayon est au bout de
/// l'itinéraire ; le curseur, s'il y en a un, propose d'en générer la suite.
SceneSpec sketchPreviewScene(SketchPreviewing m) => SceneSpec(
  layers: [
    (ref, cam) => [?ref.watch(searchResultItemProvider(cam))],
    (ref, cam) => [?ref.watch(localizationItemProvider(cam))],
    (ref, cam) => [?ref.watch(tripEndItemProvider(m.tripId, cam))],
    (ref, cam) => [?ref.watch(tripOriginItemProvider(m.tripId, cam))],
    (ref, cam) => [?ref.watch(pencilItemProvider(cam))],
    // À vélo, le type de route colore le tracé (arrive après l'aperçu).
    (ref, cam) => sketchRiskItems(
      ref
          .watch(
            proposalWaysProvider((
              tripId: m.tripId,
              proposalId: m.preview.proposalId,
            )),
          )
          .value,
      cam,
    ),
    (ref, cam) => sketchPreviewItems(m.preview, cam, sketchStyle: true),
    (ref, cam) => ref.watch(allSegmentItemProvider(m.tripId, cam)),
  ],
);
