import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_application/trip_application.dart';
import 'package:trip_map_modes/trip_map_modes.dart';
import 'package:vamos_cartographie/core/l10n/l10n.dart';
import 'package:vamos_cartographie/data/trip/pin/injection/pin_store.dart';
import 'package:vamos_cartographie/screens/map/camera/map_camera_provider.dart';
import 'package:vamos_cartographie/screens/map/modes/trip_edit/pin/pin_popup.dart';

void main() {
  const at = LatLng(48, -4);
  const camping = (id: 'way/42', category: 'camping', name: 'Camping du Lac');
  final trip = TripId('t');
  final id = PinId('p');

  Future<void> show(WidgetTester tester, PinRemoteModel pin) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(pinStoreProvider(trip).notifier)
        .emit(PinStore.fromRemote([pin]));
    final camera = container.read(mapCameraProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Stack(
            fit: StackFit.expand,
            children: [
              FlutterMap(
                mapController: camera.mapController,
                options: MapOptions(
                  onMapReady: camera.markReady,
                  initialCenter: at,
                  initialZoom: 10,
                ),
                children: const [],
              ),
              // Comme dans l'app : pas de menu avant que la carte soit prête.
              ValueListenableBuilder(
                valueListenable: camera.ready,
                builder: (_, ready, _) => ready
                    ? PinPopup(
                        pin: MapPin(id: id, tripId: trip),
                        remove: Transition.stay(),
                        deselect: Transition.stay(),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("sans titre, un pin montre le nom de son aménité", (t) async {
    await show(t, PinRemoteModel(id: id, position: at, poi: camping));
    expect(find.text('Camping du Lac'), findsOneWidget);
    expect(find.text('Campings'), findsOneWidget);
  });

  testWidgets("renommé, il dit toujours où il est posé", (t) async {
    await show(
      t,
      PinRemoteModel(id: id, position: at, title: 'Nuit 2', poi: camping),
    );
    expect(find.text('Nuit 2'), findsOneWidget);
    expect(find.text('Campings · Camping du Lac'), findsOneWidget);
  });

  testWidgets("sans aménité, rien n'a changé", (t) async {
    await show(t, PinRemoteModel(id: id, position: at));
    expect(find.text('Pin sans titre'), findsOneWidget);
  });
}
