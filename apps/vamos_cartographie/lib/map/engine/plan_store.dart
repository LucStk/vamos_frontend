import 'package:domain_core/domain_core.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_engine/map_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';

part 'plan_store.g.dart';

/// L'éditeur de plan, monté.
///
/// Tout ce qu'il fait est dans `PlanEditor` (`trip_application`), auprès de
/// `RouteEditor` : ici on ne lui donne que ce qu'il ne peut pas avoir —
/// l'appareil où les plans sont gardés, la caméra qui traduit les
/// coordonnées, la route telle qu'elle est.
///
/// Monté ici plutôt qu'avec les autres stores : son pont de coordonnées est la
/// caméra, et sa durée de vie suit le mode.
///
/// La scène et les panneaux le lisent par [currentPlanProvider].
@Riverpod(keepAlive: true)
class PlanStoreNotifier extends _$PlanStoreNotifier with PlanEditor {
  @override
  PlanStore build(TripId tripId) {
    // Le tracé en mémoire ne vit que dans l'outil : en sortir le laisse sur
    // l'appareil, d'où la carte le propose à reprendre. C'est ce que
    // `retainedSlots` disait du temps où il vivait dans un slot.
    ref.listen(mapModeProvider, (_, next) {
      if (next is! SketchToolMode) forgetInMemory();
      // Hors de la gomme, la carte montre de nouveau le disque.
      if (next is! SketchErasing) forgetRub();
      // Annuler / Rétablir ne valent que dans l'édition : la lecture, ou un
      // autre voyage, ne doivent pas y revenir plus tard.
      if (next is! TripMode ||
          next is TripReadyMode ||
          next is TripLoadingMode) {
        forgetHistory();
      }
    });
    return PlanStore.idle;
  }

  @override
  StoredSketchesRepository get plansRepo =>
      ref.read(routeSketchesRepositoryProvider);

  @override
  SketchProjector get projector => _CameraProjector(ref.read(mapCameraProvider));

  @override
  List<StoredSketch> get keptPlans =>
      ref.read(storedSketchesProvider(tripId)).value ?? const [];

  @override
  RouteFields? get route => ref.read(routeStoreProvider(tripId)).route?.current;

  @override
  void plansChanged() => ref.invalidate(storedSketchesProvider(tripId));

  @override
  Future<void> movePin(PinId pin, LatLng to) =>
      ref.read(pinStoreProvider(tripId).notifier).movePin(pin, to);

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

  @override
  RouteAnchor? toRouteAnchor(SketchAnchor anchor) =>
      anchor.toRouteAnchor(_camera);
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
