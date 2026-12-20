import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/data/trip/route/injection/route_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/engine/plan_store.dart';
import 'package:vamos_cartographie/screens/map/modes/shared/cursor_panel.dart';
import 'package:vamos_cartographie/core/l10n/app_locale_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:path_editor/path_editor.dart';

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
  _moved(
    ref,
    messenger,
    tripId,
    result,
    forward
        ? ref.read(appLocalizationsProvider).routeAdvanceFailed
        : ref.read(appLocalizationsProvider).routeRetreatFailed,
  );
}

/// Pose le curseur de la route en [target], sur un calque de [plans] : la
/// route le suit tout de suite, puis le serveur confirme (voir
/// `RouteEditor.moveCursor`). En cas d'échec, elle revient où elle était.
Future<void> placeRouteCursor(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  LatLng target,
  List<StoredSketch> plans, {
  required bool forwardIfUnknown,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final result = await ref
      .read(routeStoreProvider(tripId).notifier)
      .moveCursor(target, plans, forwardIfUnknown: forwardIfUnknown);
  _moved(
    ref,
    messenger,
    tripId,
    result,
    ref.read(appLocalizationsProvider).routeFollowFailed,
  );
}

/// La fin de la route a bougé au serveur : les pins qu'elle a rejoints ou
/// quittés ont changé de nature, on relit tout. Un échec est dit.
void _moved(
  WidgetRef ref,
  ScaffoldMessengerState? messenger,
  TripId tripId,
  Either<Failure, EditRoutePayload> result,
  String failed,
) => result.fold(
  (failure) => messenger?.showSnackBar(
    SnackBar(
      content: Text(
        ref
            .read(appLocalizationsProvider)
            .actionFailed(
              failed,
              ref.read(appLocalizationsProvider).failure(failure),
            ),
      ),
    ),
  ),
  (_) {
    layersChangedOnServer(ref, tripId);
    ref.invalidate(reloadedTripProvider(tripId));
    ref.read(reloadedTripProvider(tripId).future);
  },
);

/// Tire un calque neuf de l'arrivée de la route (de son origine, tant qu'elle
/// n'a aucun point) jusqu'à [at] : l'itinéraire calculé ([computed]), ou une
/// ligne droite. Puis la route avance sur lui jusqu'à [at].
///
/// La route ne se trace pas elle-même : elle suit ses calques.
Future<void> lineToCursor(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  WorldOffset at, {
  required bool computed,
}) async {
  final from = traceStart(ref, tripId);
  if (from == null) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final plans = ref.read(planStoreProvider(tripId).notifier);
  final camera = ref.read(mapCameraProvider);
  try {
    if (computed) {
      final failure = await plans.computeLine([
        camera.worldOffsetToLatLng(from.point),
        camera.worldOffsetToLatLng(at),
      ]);
      if (failure != null) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(ref.read(appLocalizationsProvider).failure(failure)),
          ),
        );
      }
    } else {
      plans.dispatch(.drawLine(from: from.point, joints: const [], end: at));
      await plans.writes;
    }
  } on Object catch (e) {
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          ref.read(appLocalizationsProvider).layerCreateFailed('$e'),
        ),
      ),
    );
    return;
  }
  if (!context.mounted) return;
  await moveRouteEnd(ref, context, tripId, at, forward: true);
}

/// Le serveur a changé des calques ou des compositions du voyage : on les
/// relit.
void layersChangedOnServer(WidgetRef ref, TripId tripId) {
  ref
      .read(planStoreProvider(tripId).notifier)
      .dispatch(const .routeMovedPlans());
  ref.invalidate(storedCompositionsProvider(tripId));
}
