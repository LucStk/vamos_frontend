import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/route/injection/route_store.dart';
import 'package:vamos_cartographie/domain_features/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/map/engine/plan_store.dart';

/// Le voyage suit un itinéraire : la route peut avancer sur lui.
bool followsItinerary(WidgetRef ref, TripId tripId) =>
    (ref.watch(storedCompositionsProvider(tripId)).value ?? const []).any(
      (c) => c.followed,
    );

/// Déplace l'arrivée de la route jusqu'au plus près de [at] : en avant sur
/// l'itinéraire suivi ([forward]), ou en arrière sur la route. Les calques
/// dont un bout tenait à l'arrivée y ont été épinglés, et les pins que la
/// route a rejoints ou quittés ont changé de nature : on relit tout.
Future<void> moveRouteEnd(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  WorldOffset at, {
  required bool forward,
}) async {
  final target = ref.read(mapCameraProvider).worldOffsetToLatLng(at);
  ref.applyTransition(CursorActions.clear());
  return moveRouteEndTo(ref, context, tripId, target, forward: forward);
}

/// Comme [moveRouteEnd], jusqu'au plus près de [target].
Future<void> moveRouteEndTo(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  LatLng target, {
  required bool forward,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final editor = ref.read(routeStoreProvider(tripId).notifier);
  final result = forward
      ? await editor.advanceRoute(target)
      : await editor.retreatRoute(target);
  result.fold(
    (failure) => messenger?.showSnackBar(
      SnackBar(
        content: Text(
          forward
              ? "La route n'a pas pu avancer : ${failure.message}"
              : "La route n'a pas pu reculer : ${failure.message}",
        ),
      ),
    ),
    (_) {
      layersChangedOnServer(ref, tripId);
      ref.invalidate(reloadedTripProvider(tripId));
      ref.read(reloadedTripProvider(tripId).future);
    },
  );
}

/// Le serveur a changé des calques ou des compositions du voyage : on les
/// relit.
void layersChangedOnServer(WidgetRef ref, TripId tripId) {
  ref.read(planStoreProvider(tripId).notifier).routeMovedPlans();
  ref.invalidate(storedCompositionsProvider(tripId));
}
