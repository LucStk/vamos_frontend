import 'package:dartz/dartz.dart';
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/domain_features/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/domain_features/trip/injection/trip_data_loader.dart';
import 'package:vamos_cartographie/l10n/l10n.dart';

/// Le pin [id] devient une étape de la route : même contenu.
Future<void> pinToWaypoint(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  PinId id,
) => _convert(
  ref,
  context,
  tripId,
  ref.read(pinRepositoryProvider).pinToWaypoint(id),
  failed: context.l10n.pinToWaypointFailed,
);

/// L'étape [id] quitte la route et redevient un pin : même contenu.
Future<void> waypointToPin(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  WaypointId id,
) => _convert(
  ref,
  context,
  tripId,
  ref.read(pinRepositoryProvider).waypointToPin(id),
  failed: context.l10n.waypointToPinFailed,
);

/// Les étapes et les pins changent ensemble : on relit le voyage.
Future<void> _convert(
  WidgetRef ref,
  BuildContext context,
  TripId tripId,
  Future<Either<Failure, void>> conversion, {
  required String failed,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final result = await conversion;
  await result.fold(
    (failure) async => messenger?.showSnackBar(
      SnackBar(content: Text(l10n.actionFailed(failed, l10n.failure(failure)))),
    ),
    (_) => ref.refresh(reloadedTripProvider(tripId).future),
  );
}
