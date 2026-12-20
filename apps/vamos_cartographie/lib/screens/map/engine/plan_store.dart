import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/trip_history.dart';
import 'package:path_editor/path_editor.dart';

part 'plan_store.g.dart';

/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (le noyau `path_editor`) : ici on
/// ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].
@Riverpod(keepAlive: true)
class PlanStoreNotifier extends _$PlanStoreNotifier with PlanEditor<TripId> {
  @override
  PlanStore build(TripId tripId) {
    // Le tracé en mémoire ne vit que dans l'outil : en sortir le laisse sur
    // l'appareil, d'où la carte le propose à reprendre. C'est ce que
    // `retainedSlots` disait du temps où il vivait dans un slot.
    ref.listen(mapModeProvider, (_, next) {
      if (next is! SketchToolMode) dispatch(const .forgetInMemory());
      // Hors de la gomme, la carte montre de nouveau le disque.
      if (next is! SketchErasing) dispatch(const .forgetRub());
    });
    return PlanStore.idle;
  }

  @override
  TripId get owner => tripId;

  @override
  StoredSketchesRepository<TripId> get plansRepo =>
      ref.read(routeSketchesRepositoryProvider);

  @override
  SketchProjector get projector =>
      _CameraProjector(ref.read(mapCameraProvider));

  @override
  List<StoredSketch> get keptPlans =>
      ref.read(storedSketchesProvider(tripId)).value ?? const [];

  @override
  void plansChanged() => ref.invalidate(storedSketchesProvider(tripId));

  @override
  TripHistoryNotifier get history =>
      ref.read(tripHistoryProvider(tripId).notifier);

  @override
  void reportFailure(String what, Object error, StackTrace stack) =>
      debugPrint('$what : $error\n$stack');
}

/// Le pont des coordonnées, c'est la caméra.
///
/// Lue à chaque appel : un tracé se garde avec la caméra du moment, et deux
/// gestes séparés par un zoom ne doivent pas se traduire avec la même.
final class _CameraProjector implements SketchProjector {
  const _CameraProjector(this._camera);

  final MapCameraReader _camera;

  @override
  LatLng toLatLng(WorldOffset point) => _camera.worldOffsetToLatLng(point);

  @override
  WorldOffset toWorld(LatLng point) => _camera.latLngToWorldOffset(point);
}

/// L'édition de plan du voyage ouvert, pour la scène et les panneaux.
///
/// Sans voyage ouvert, un état au repos : une carte sans voyage n'a pas de
/// tracé en cours, et personne n'a à s'en inquiéter.
///
/// Pas de `select` ici : un `PlanStore` n'a pas d'égalité de valeur, donc
/// chaque point dessiné prévient ses lecteurs — c'est voulu, c'est ce que la
/// carte doit redessiner. Les lecteurs qui ne tiennent qu'à une bascule
/// sélectionnent eux-mêmes ce qui les intéresse.
@Riverpod(keepAlive: true)
PlanStore currentPlan(Ref ref) {
  final mode = ref.watch(mapModeProvider);
  return mode is TripMode
      ? ref.watch(planStoreProvider(mode.tripId))
      : PlanStore.idle;
}
