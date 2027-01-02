import 'package:dartz/dartz.dart' show Either;
import 'package:domain_core/domain_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/domain/notification_type.dart';
import 'package:vamos_cartographie/core/injection/notification_provider.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/account/auth/providers/auth_providers.dart';
import 'package:vamos_cartographie/data/shared/geosearch/domain/place_result.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/data/trip/route/injection/stored_sketches_store.dart';
import 'package:vamos_cartographie/data/trip/trip/injection/my_trips_provider.dart';
import 'package:vamos_cartographie/screens/account/auth/sign_in_required_dialog.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/engine/mode_machine.dart';
import 'package:vamos_cartographie/screens/map/layers/poi_layer_provider.dart';
import 'package:vamos_cartographie/screens/map/objects/poi/poi_near.dart';
import 'package:vamos_cartographie/screens/map/ui/shared/menus/map_point_menu.dart';

/// « Ajouter à un voyage » : déplie mes voyages sous l'action, le dernier
/// modifié d'abord. En toucher un y ajoute aussitôt ce que désigne le menu,
/// sans l'ouvrir.
class AddToTripAction extends ConsumerStatefulWidget {
  const AddToTripAction({super.key, required this.add});

  /// Un pin en [at], ou sur l'aménité qui s'y trouve ; [title] null : sans
  /// titre.
  AddToTripAction.pin({super.key, required WorldOffset at, String? title})
    : add = ((ref, trip) => _addPin(ref, trip, at, title));

  /// Un calque, copie de l'itinéraire officiel [route].
  AddToTripAction.route(PlaceResult route, {super.key})
    : add = ((ref, trip) => ref
          .read(layersStoreProvider(trip.id).notifier)
          .addOfficialRoute(route.id));

  /// Ajoute au voyage. Le menu se referme aussitôt après l'appel : `ref` ne
  /// se lit pas plus tard.
  final Future<Either<Failure, Object>> Function(WidgetRef ref, Trip trip) add;

  @override
  ConsumerState<AddToTripAction> createState() => _AddToTripActionState();
}

class _AddToTripActionState extends ConsumerState<AddToTripAction> {
  bool _open = false;

  void _toggle() {
    if (ref.read(currentUserIdProvider) == null) {
      ref.read(appModeMachineProvider.notifier).dismissOverlay();
      showSignInRequiredDialog(
        context,
        message: context.l10n.signInRequiredAddToTrip,
      );
      return;
    }
    setState(() => _open = !_open);
  }

  /// Le menu se referme tout de suite ; une notification dit que c'est fait.
  /// L'échec, lui, s'annonce déjà de lui-même (`ErrorHandler.logError`).
  Future<void> _addTo(Trip trip) async {
    final notifications = ref.read(notificationQueueProvider.notifier);
    final added = context.l10n.addedToTrip(_titleOf(context, trip));
    final adding = widget.add(ref, trip);

    ref.read(appModeMachineProvider.notifier).dismissOverlay();
    final result = await adding;
    if (result.isRight()) {
      notifications.show(message: added, type: NotificationType.success);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MapMenuAction(
        icon: _open ? Icons.expand_less : Icons.playlist_add,
        label: context.l10n.addToTrip,
        onTap: _toggle,
      ),
      if (_open) _trips(context),
    ],
  );

  Widget _trips(BuildContext context) {
    final l10n = context.l10n;
    return switch (ref.watch(myTripsByUpdateProvider)) {
      AsyncValue(value: final trips?) when trips.isEmpty => _Message(
        l10n.tripLibraryEmpty,
      ),
      AsyncValue(value: final trips?) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280, maxHeight: 220),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final trip in trips)
                InkWell(
                  onTap: () => _addTo(trip),
                  child: Padding(
                    // Aligné sur le texte de l'action.
                    padding: const EdgeInsets.fromLTRB(48, 10, 16, 10),
                    child: Text(
                      _titleOf(context, trip),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      AsyncValue(hasError: true) => _Message(l10n.tripLibraryLoadFailed),
      _ => const Padding(
        padding: EdgeInsets.all(12),
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
    };
  }
}

Future<Either<Failure, Object>> _addPin(
  WidgetRef ref,
  Trip trip,
  WorldOffset at,
  String? title,
) {
  final camera = ref.read(mapCameraProvider);
  final place =
      poiNear(ref.read(poiLayerProvider).points, camera, at, within: 1) ??
      (position: camera.worldOffsetToLatLng(at), poi: null);
  return ref
      .read(pinStoreProvider(trip.id).notifier)
      .createPin(place, title: title ?? '');
}

String _titleOf(BuildContext context, Trip trip) =>
    trip.title.isEmpty ? context.l10n.tripUntitled : trip.title;

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(48, 4, 16, 12),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    ),
  );
}
